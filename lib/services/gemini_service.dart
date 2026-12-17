import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AiParsedTransaction {
  final String type;
  final String category;
  final String account;
  final double amount;
  final String note;
  final String? imagePath;

  AiParsedTransaction({
    required this.type,
    required this.category,
    required this.account,
    required this.amount,
    required this.note,
    this.imagePath,
  });
}

class GeminiService {
  static const String _envApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _cachedModelKey = 'gemini_last_working_model';
  static const List<String> _defaultModels = [
    'gemini-2.5-flash',
    'gemini-2.5-flash-lite',
    'gemini-flash-latest',
  ];
  static const Duration _timeout = Duration(seconds: 20);

  Future<String> _getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('gemini_api_key')?.trim() ?? '';
    return saved.isNotEmpty ? saved : _envApiKey;
  }

  Future<List<String>> _getOrderedModels() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cachedModelKey);
    if (cached != null && _defaultModels.contains(cached)) {
      return [cached, ..._defaultModels.where((m) => m != cached)];
    }
    return _defaultModels;
  }

  Future<void> _saveWorkingModel(String model) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cachedModelKey, model);
  }

  Future<String> saveReceiptLocally(File file) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'struk_kyy_ai'));
    if (!await folder.exists()) await folder.create(recursive: true);
    final saved = await file.copy(
      p.join(folder.path, 'struk_${DateTime.now().millisecondsSinceEpoch}.jpg'),
    );
    return saved.path;
  }

  String _prompt(List<String> categories, List<String> accounts) => '''
Kamu asisten keuangan Kyy AI. Ekstrak 1 transaksi atau item anggaran dari input/gambar.
- "tipe": "pengeluaran", "pemasukan", atau "anggaran" (pilih "anggaran" jika berupa rencana/daftar budget).
- "kategori": pilih paling cocok dari [${categories.join(', ')}]. Jika ragu pilih "Lainnya".
- "akun": pilih dari [${accounts.join(', ')}]. Jika tidak disebut gunakan "Cash".
- "nominal": angka bulat murni (contoh: 20k = 20000, 1,5jt = 1500000, 35rb = 35000). Jika struk belanja, wajib ambil TOTAL AKHIR setelah pajak/diskon.
- "catatan": ringkasan singkat (nama toko / barang / deskripsi).
''';

  Map<String, dynamic> _buildGenerationConfig(String model) {
    final config = <String, dynamic>{
      'temperature': 0.1,
      'responseMimeType': 'application/json',
      'responseSchema': {
        'type': 'OBJECT',
        'properties': {
          'tipe': {
            'type': 'STRING',
            'enum': ['pengeluaran', 'pemasukan', 'anggaran'],
          },
          'kategori': {'type': 'STRING'},
          'akun': {'type': 'STRING'},
          'nominal': {'type': 'NUMBER'},
          'catatan': {'type': 'STRING'},
        },
        'required': ['tipe', 'kategori', 'akun', 'nominal', 'catatan'],
      },
    };
    if (model.contains('2.5')) {
      config['thinkingConfig'] = {'thinkingBudget': 256};
    }
    return config;
  }

  Future<http.Response> _postWithFallback(
    String key,
    List parts,
  ) async {
    final models = await _getOrderedModels();
    final errors = <String>[];

    for (final model in models) {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$key',
      );
      try {
        var config = _buildGenerationConfig(model);
        var res = await http
            .post(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {'parts': parts}
                ],
                'generationConfig': config,
              }),
            )
            .timeout(_timeout);

        if (res.statusCode == 400 && config.containsKey('thinkingConfig')) {
          config.remove('thinkingConfig');
          res = await http
              .post(
                url,
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({
                  'contents': [
                    {'parts': parts}
                  ],
                  'generationConfig': config,
                }),
              )
              .timeout(_timeout);
        }

        if (res.statusCode == 200) {
          await _saveWorkingModel(model);
          return res;
        }
        errors.add('$model (${res.statusCode})');
      } on TimeoutException {
        errors.add('$model (timeout)');
      } catch (e) {
        errors.add('$model (gagal)');
      }
    }
    throw Exception('Semua model gagal: ${errors.join(' | ')}');
  }

  Future<AiParsedTransaction> parseText(
    String input,
    List<String> categories,
    List<String> accounts,
  ) async {
    final key = await _getApiKey();
    if (key.isEmpty) {
      throw Exception('Gemini API Key belum diatur. Isi di menu Settings atau GitHub Secrets.');
    }
    final res = await _postWithFallback(key, [
      {'text': '${_prompt(categories, accounts)}\nInput: "$input"'}
    ]);
    return _decode(res.body);
  }

  Future<AiParsedTransaction> parseReceipt(
    File image,
    List<String> categories,
    List<String> accounts,
  ) async {
    final key = await _getApiKey();
    if (key.isEmpty) {
      throw Exception('Gemini API Key belum diatur. Isi di menu Settings atau GitHub Secrets.');
    }
    final localPath = await saveReceiptLocally(image);
    final b64 = base64Encode(await File(localPath).readAsBytes());
    final res = await _postWithFallback(key, [
      {
        'text': '${_prompt(categories, accounts)}\nBaca total harga akhir, nama toko/item, dan kategori paling sesuai dari gambar ini.'
      },
      {
        'inline_data': {'mime_type': 'image/jpeg', 'data': b64}
      },
    ]);
    return _decode(res.body, imagePath: localPath);
  }

  AiParsedTransaction _decode(String body, {String? imagePath}) {
    final jsonRes = jsonDecode(body);
    final rawText = (jsonRes['candidates'][0]['content']['parts'][0]['text'] as String)
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final startIdx = rawText.indexOf('{');
    final endIdx = rawText.lastIndexOf('}');
    final cleanJson = (startIdx != -1 && endIdx != -1 && endIdx > startIdx)
        ? rawText.substring(startIdx, endIdx + 1)
        : rawText;

    final map = jsonDecode(cleanJson) as Map<String, dynamic>;
    final rawNominal = map['nominal'];
    double amount = 0.0;
    if (rawNominal is num) {
      amount = rawNominal.toDouble();
    } else if (rawNominal != null) {
      amount = double.tryParse(rawNominal.toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    }

    final rawType = (map['tipe'] ?? 'pengeluaran').toString().toLowerCase();
    String safeType = 'pengeluaran';
    if (rawType.contains('masuk')) {
      safeType = 'pemasukan';
    } else if (rawType.contains('anggar')) {
      safeType = 'anggaran';
    }

    return AiParsedTransaction(
      type: safeType,
      category: (map['kategori'] ?? 'Lainnya').toString(),
      account: (map['akun'] ?? 'Cash').toString(),
      amount: amount,
      note: (map['catatan'] ?? '').toString(),
      imagePath: imagePath,
    );
  }
}
