import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DbService {
  static final DbService instance = DbService._internal();
  DbService._internal();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, 'kyy_ai_v2.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE accounts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT UNIQUE,
            balance REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE budgets (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT UNIQUE,
            limit_amount REAL,
            spent_amount REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT,
            category TEXT,
            account_name TEXT,
            amount REAL,
            note TEXT,
            date TEXT,
            image_path TEXT
          )
        ''');

        await db.insert('accounts', {'name': 'Cash', 'balance': 0.0});
        await db.insert('accounts', {'name': 'Bank', 'balance': 0.0});
        await db.insert('accounts', {'name': 'E-Wallet', 'balance': 0.0});

        final defaultCategories = {
          'Makan': 1000000.0,
          'Transportasi': 300000.0,
          'Motor': 500000.0,
          'Belanja': 500000.0,
          'Tagihan': 500000.0,
          'Gaji': 0.0,
          'Lainnya': 300000.0,
        };
        for (final entry in defaultCategories.entries) {
          await db.insert('budgets', {
            'category': entry.key,
            'limit_amount': entry.value,
            'spent_amount': 0.0,
          });
        }
      },
    );
    return _db!;
  }

  Future<void> addTransaction({
    required String type,
    required String category,
    required String accountName,
    required double amount,
    required String note,
    String? imagePath,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      // Jika tipe "anggaran", langsung masukkan/update batas anggaran kategori
      if (type == 'anggaran') {
        final bRows = await txn.query('budgets', where: 'category = ?', whereArgs: [category]);
        if (bRows.isNotEmpty) {
          await txn.update(
            'budgets',
            {'limit_amount': amount},
            where: 'category = ?',
            whereArgs: [category],
          );
        } else {
          await txn.insert('budgets', {
            'category': category,
            'limit_amount': amount,
            'spent_amount': 0.0,
          });
        }
        return;
      }

      await txn.insert('transactions', {
        'type': type,
        'category': category,
        'account_name': accountName,
        'amount': amount,
        'note': note,
        'date': DateTime.now().toIso8601String(),
        'image_path': imagePath,
      });

      final accRows = await txn.query('accounts', where: 'name = ?', whereArgs: [accountName]);
      if (accRows.isNotEmpty) {
        final currentBal = (accRows.first['balance'] as num).toDouble();
        final newBal = type == 'pemasukan' ? currentBal + amount : currentBal - amount;
        await txn.update('accounts', {'balance': newBal}, where: 'name = ?', whereArgs: [accountName]);
      }

      if (type == 'pengeluaran') {
        final bRows = await txn.query('budgets', where: 'category = ?', whereArgs: [category]);
        if (bRows.isNotEmpty) {
          final spent = (bRows.first['spent_amount'] as num).toDouble();
          await txn.update(
            'budgets',
            {'spent_amount': spent + amount},
            where: 'category = ?',
            whereArgs: [category],
          );
        } else {
          await txn.insert('budgets', {
            'category': category,
            'limit_amount': 0.0,
            'spent_amount': amount,
          });
        }
      }
    });
  }

  /// Hapus transaksi dan otomatis kembalikan saldo akun + anggaran
  Future<void> deleteTransaction(Map<String, dynamic> tx) async {
    final db = await database;
    final id = tx['id'] as int;
    final type = tx['type'].toString();
    final category = tx['category'].toString();
    final accountName = tx['account_name'].toString();
    final amount = (tx['amount'] as num).toDouble();

    await db.transaction((txn) async {
      if (type == 'transfer' && accountName.contains(' -> ')) {
        final parts = accountName.split(' -> ');
        if (parts.length == 2) {
          final fromAcc = parts[0].trim();
          final toAcc = parts[1].trim();
          final fRows = await txn.query('accounts', where: 'name = ?', whereArgs: [fromAcc]);
          final tRows = await txn.query('accounts', where: 'name = ?', whereArgs: [toAcc]);
          if (fRows.isNotEmpty) {
            final fBal = (fRows.first['balance'] as num).toDouble();
            await txn.update('accounts', {'balance': fBal + amount}, where: 'name = ?', whereArgs: [fromAcc]);
          }
          if (tRows.isNotEmpty) {
            final tBal = (tRows.first['balance'] as num).toDouble();
            await txn.update('accounts', {'balance': tBal - amount}, where: 'name = ?', whereArgs: [toAcc]);
          }
        }
      } else {
        final accRows = await txn.query('accounts', where: 'name = ?', whereArgs: [accountName]);
        if (accRows.isNotEmpty) {
          final currentBal = (accRows.first['balance'] as num).toDouble();
          final newBal = type == 'pemasukan' ? currentBal - amount : currentBal + amount;
          await txn.update('accounts', {'balance': newBal}, where: 'name = ?', whereArgs: [accountName]);
        }
        if (type == 'pengeluaran') {
          final bRows = await txn.query('budgets', where: 'category = ?', whereArgs: [category]);
          if (bRows.isNotEmpty) {
            final spent = (bRows.first['spent_amount'] as num).toDouble();
            final newSpent = (spent - amount) < 0 ? 0.0 : (spent - amount);
            await txn.update(
              'budgets',
              {'spent_amount': newSpent},
              where: 'category = ?',
              whereArgs: [category],
            );
          }
        }
      }
      await txn.delete('transactions', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<void> transferBetweenAccounts({
    required String fromAccount,
    required String toAccount,
    required double amount,
    String? note,
  }) async {
    if (fromAccount == toAccount || amount <= 0) return;
    final db = await database;
    await db.transaction((txn) async {
      final fromRows = await txn.query('accounts', where: 'name = ?', whereArgs: [fromAccount]);
      final toRows = await txn.query('accounts', where: 'name = ?', whereArgs: [toAccount]);
      if (fromRows.isNotEmpty && toRows.isNotEmpty) {
        final fromBal = (fromRows.first['balance'] as num).toDouble();
        final toBal = (toRows.first['balance'] as num).toDouble();
        await txn.update('accounts', {'balance': fromBal - amount}, where: 'name = ?', whereArgs: [fromAccount]);
        await txn.update('accounts', {'balance': toBal + amount}, where: 'name = ?', whereArgs: [toAccount]);
        await txn.insert('transactions', {
          'type': 'transfer',
          'category': 'Alokasi',
          'account_name': '$fromAccount -> $toAccount',
          'amount': amount,
          'note': (note != null && note.trim().isNotEmpty)
              ? note.trim()
              : 'Alokasi dari $fromAccount ke $toAccount',
          'date': DateTime.now().toIso8601String(),
          'image_path': null,
        });
      }
    });
  }

  Future<void> addBudgetCategory(String category, double limitAmount) async {
    final clean = category.trim();
    if (clean.isEmpty) return;
    final db = await database;
    await db.insert(
      'budgets',
      {'category': clean, 'limit_amount': limitAmount, 'spent_amount': 0.0},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> updateBudgetLimit(String category, double newLimit) async {
    final db = await database;
    await db.update('budgets', {'limit_amount': newLimit}, where: 'category = ?', whereArgs: [category]);
  }

  /// Ubah nama kategori anggaran sekaligus sinkronkan ke riwayat transaksi
  Future<void> updateBudgetCategory({
    required String oldCategory,
    required String newCategory,
    double? newLimit,
  }) async {
    final cleanNew = newCategory.trim();
    if (cleanNew.isEmpty) return;
    final db = await database;

    await db.transaction((txn) async {
      final existing = await txn.query(
        'budgets',
        where: 'category = ?',
        whereArgs: [oldCategory],
      );
      if (existing.isEmpty) return;

      final currentLimit = (existing.first['limit_amount'] as num).toDouble();
      final finalLimit = newLimit ?? currentLimit;

      if (cleanNew != oldCategory) {
        final conflict = await txn.query(
          'budgets',
          where: 'category = ?',
          whereArgs: [cleanNew],
        );
        if (conflict.isNotEmpty) return;

        await txn.update(
          'budgets',
          {'category': cleanNew, 'limit_amount': finalLimit},
          where: 'category = ?',
          whereArgs: [oldCategory],
        );
        await txn.update(
          'transactions',
          {'category': cleanNew},
          where: 'category = ?',
          whereArgs: [oldCategory],
        );
      } else if (newLimit != null) {
        await txn.update(
          'budgets',
          {'limit_amount': finalLimit},
          where: 'category = ?',
          whereArgs: [oldCategory],
        );
      }
    });
  }

  /// Hapus kategori anggaran
  Future<void> deleteBudgetCategory(String category) async {
    final db = await database;
    await db.delete('budgets', where: 'category = ?', whereArgs: [category]);
  }

  Future<void> resetAllBudgetSpent() async {
    final db = await database;
    await db.update('budgets', {'spent_amount': 0.0});
  }

  Future<void> addAccount(String name, double initialBalance) async {
    final db = await database;
    await db.insert(
      'accounts',
      {'name': name.trim(), 'balance': initialBalance},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List>> getAccounts() async {
    final db = await database;
    return db.query('accounts', orderBy: 'id ASC');
  }

  Future<List>> getBudgets() async {
    final db = await database;
    return db.query('budgets', orderBy: 'id ASC');
  }

  Future<List>> getTransactions() async {
    final db = await database;
    return db.query('transactions', orderBy: 'id DESC');
  }
}
