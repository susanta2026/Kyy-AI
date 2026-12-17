import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/db_service.dart';
import 'services/gemini_service.dart';
import 'themes/app_theme.dart';
import 'themes/page_transitions.dart';
import 'utils/currency_format.dart';
import 'widgets/ai_input_sheet.dart';
import 'widgets/liquid_glass_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const KyyAiApp());
}

class KyyAiApp extends StatefulWidget {
  const KyyAiApp({super.key});

  @override
  State<KyyAiApp> createState() => _KyyAiAppState();
}

class _KyyAiAppState extends State<KyyAiApp> {
  String _themeId = 'liquid_glass';
  String _transitionId = 'liquid_glass';
  String _userName = 'Zakky';
  bool _animateBg = true;
  bool _floatingIconsEnabled = true;
  double _animSpeed = 1.0;
  int _iconCount = 8;
  double _iconOpacity = 0.18;
  String _iconMotionModeId = 'autoTheme';
  bool _glassEnabled = true;
  double _glassBlur = 16.0;
  bool _transitionEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedThemeId = prefs.getString('theme_id') ?? 'liquid_glass';
    final t = getKyyThemeById(savedThemeId);
    setState(() {
      _themeId = savedThemeId;
      _transitionId = prefs.getString('transition_id') ?? t.defaultTransitionId;
      _userName = prefs.getString('user_name') ?? 'Zakky';
      _animateBg = prefs.getBool('animate_bg') ?? true;
      _floatingIconsEnabled = prefs.getBool('floating_icons_enabled') ?? true;
      _animSpeed = (prefs.getDouble('anim_speed') ?? 1.0).clamp(0.4, 2.5);
      _iconCount = (prefs.getInt('icon_count') ?? 8).clamp(2, 16);
      _iconOpacity = (prefs.getDouble('icon_opacity') ?? 0.18).clamp(0.06, 0.40);
      _iconMotionModeId = prefs.getString('icon_motion_mode') ?? 'autoTheme';
      _glassEnabled = prefs.getBool('glass_enabled') ?? true;
      _glassBlur = (prefs.getDouble('glass_blur') ?? t.glassBlur).clamp(6.0, 28.0);
      _transitionEnabled = prefs.getBool('transition_enabled') ?? true;
    });
  }

  Future<void> _setTheme(String id) async {
    final chosen = getKyyThemeById(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_id', id);
    await prefs.setString('transition_id', chosen.defaultTransitionId);
    await prefs.setDouble('glass_blur', chosen.glassBlur);
    setState(() {
      _themeId = id;
      _transitionId = chosen.defaultTransitionId;
      _glassBlur = chosen.glassBlur;
    });
  }

  Future<void> _resetAnimationDefaults() async {
    final t = getKyyThemeById(_themeId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('animate_bg', true);
    await prefs.setBool('floating_icons_enabled', true);
    await prefs.setDouble('anim_speed', 1.0);
    await prefs.setInt('icon_count', 8);
    await prefs.setDouble('icon_opacity', 0.18);
    await prefs.setString('icon_motion_mode', 'autoTheme');
    await prefs.setBool('glass_enabled', true);
    await prefs.setDouble('glass_blur', t.glassBlur);
    await prefs.setBool('transition_enabled', true);
    await prefs.setString('transition_id', t.defaultTransitionId);
    setState(() {
      _animateBg = true;
      _floatingIconsEnabled = true;
      _animSpeed = 1.0;
      _iconCount = 8;
      _iconOpacity = 0.18;
      _iconMotionModeId = 'autoTheme';
      _glassEnabled = true;
      _glassBlur = t.glassBlur;
      _transitionEnabled = true;
      _transitionId = t.defaultTransitionId;
    });
  }

  Future<void> _setTransition(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('transition_id', id);
    setState(() => _transitionId = id);
  }

  Future<void> _setUserName(String name) async {
    final clean = name.trim().isEmpty ? 'Zakky' : name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', clean);
    setState(() => _userName = clean);
  }

  Future<void> _setBool(String key, bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, val);
  }

  Future<void> _setDouble(String key, double val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, val);
  }

  Future<void> _setInt(String key, int val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, val);
  }

  Future<void> _setString(String key, String val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, val);
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = getKyyThemeById(_themeId);
    return MaterialApp(
      title: 'Kyy AI',
      debugShowCheckedModeBanner: false,
      theme: currentTheme.toThemeData(),
      builder: (_, child) => GlassSettingsScope(
        blurStrength: _glassBlur,
        child: child ?? const SizedBox.shrink(),
      ),
      home: MainShell(
        theme: currentTheme,
        userName: _userName,
        animateBg: _animateBg,
        floatingIconsEnabled: _floatingIconsEnabled,
        animSpeed: _animSpeed,
        iconCount: _iconCount,
        iconOpacity: _iconOpacity,
        iconMotionModeId: _iconMotionModeId,
        glassEnabled: _glassEnabled,
        glassBlur: _glassBlur,
        transitionEnabled: _transitionEnabled,
        transitionId: _transitionId,
        onThemeChanged: _setTheme,
        onTransitionChanged: _setTransition,
        onUserNameChanged: _setUserName,
        onAnimateBgChanged: (v) {
          _setBool('animate_bg', v);
          setState(() => _animateBg = v);
        },
        onFloatingIconsChanged: (v) {
          _setBool('floating_icons_enabled', v);
          setState(() => _floatingIconsEnabled = v);
        },
        onAnimSpeedChanged: (v) {
          _setDouble('anim_speed', v);
          setState(() => _animSpeed = v);
        },
        onIconCountChanged: (v) {
          _setInt('icon_count', v);
          setState(() => _iconCount = v);
        },
        onIconOpacityChanged: (v) {
          _setDouble('icon_opacity', v);
          setState(() => _iconOpacity = v);
        },
        onIconMotionModeChanged: (v) {
          _setString('icon_motion_mode', v);
          setState(() => _iconMotionModeId = v);
        },
        onGlassEnabledChanged: (v) {
          _setBool('glass_enabled', v);
          setState(() => _glassEnabled = v);
        },
        onGlassBlurChanged: (v) {
          _setDouble('glass_blur', v);
          setState(() => _glassBlur = v);
        },
        onTransitionEnabledChanged: (v) {
          _setBool('transition_enabled', v);
          setState(() => _transitionEnabled = v);
        },
        onResetAnimationDefaults: _resetAnimationDefaults,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final KyyTheme theme;
  final String userName;
  final bool animateBg;
  final bool floatingIconsEnabled;
  final double animSpeed;
  final int iconCount;
  final double iconOpacity;
  final String iconMotionModeId;
  final bool glassEnabled;
  final double glassBlur;
  final bool transitionEnabled;
  final String transitionId;
  final ValueChanged<String> onThemeChanged;
  final ValueChanged<String> onTransitionChanged;
  final ValueChanged<String> onUserNameChanged;
  final ValueChanged<bool> onAnimateBgChanged;
  final ValueChanged<bool> onFloatingIconsChanged;
  final ValueChanged<double> onAnimSpeedChanged;
  final ValueChanged<int> onIconCountChanged;
  final ValueChanged<double> onIconOpacityChanged;
  final ValueChanged<String> onIconMotionModeChanged;
  final ValueChanged<bool> onGlassEnabledChanged;
  final ValueChanged<double> onGlassBlurChanged;
  final ValueChanged<bool> onTransitionEnabledChanged;
  final Future<void> Function() onResetAnimationDefaults;

  const MainShell({
    super.key,
    required this.theme,
    required this.userName,
    required this.animateBg,
    required this.floatingIconsEnabled,
    required this.animSpeed,
    required this.iconCount,
    required this.iconOpacity,
    required this.iconMotionModeId,
    required this.glassEnabled,
    required this.glassBlur,
    required this.transitionEnabled,
    required this.transitionId,
    required this.onThemeChanged,
    required this.onTransitionChanged,
    required this.onUserNameChanged,
    required this.onAnimateBgChanged,
    required this.onFloatingIconsChanged,
    required this.onAnimSpeedChanged,
    required this.onIconCountChanged,
    required this.onIconOpacityChanged,
    required this.onIconMotionModeChanged,
    required this.onGlassEnabledChanged,
    required this.onGlassBlurChanged,
    required this.onTransitionEnabledChanged,
    required this.onResetAnimationDefaults,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  String _historyFilter = 'semua';
  final _searchCtrl = TextEditingController();

  List<Map<String, dynamic>> _accounts = [];
  List<Map<String, dynamic>> _budgets = [];
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final acc = await DbService.instance.getAccounts();
    final bud = await DbService.instance.getBudgets();
    final tx = await DbService.instance.getTransactions();
    if (!mounted) return;
    setState(() {
      _accounts = acc;
      _budgets = bud;
      _transactions = tx;
    });
  }

  double get _totalBalance =>
      _accounts.fold(0.0, (s, e) => s + (e['balance'] as num).toDouble());
  double get _totalIncome => _transactions
      .where((t) => t['type'] == 'pemasukan')
      .fold(0.0, (s, e) => s + (e['amount'] as num).toDouble());
  double get _totalExpense => _transactions
      .where((t) => t['type'] == 'pengeluaran')
      .fold(0.0, (s, e) => s + (e['amount'] as num).toDouble());

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: TextStyle(color: widget.theme.textPrimary)),
        backgroundColor: widget.theme.surfaceColorFallback(),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  void _openAiSheet() {
    final categories = _budgets.map((e) => e['category'].toString()).toList();
    final accounts = _accounts.map((e) => e['name'].toString()).toList();
    showLiquidGlassSheet(
      context: context,
      theme: widget.theme,
      glassEnabled: widget.glassEnabled,
      builder: (_) => AiInputSheetContent(
        theme: widget.theme,
        glassEnabled: widget.glassEnabled,
        categories: categories,
        accounts: accounts,
        onSave: (tx) async {
          await DbService.instance.addTransaction(
            type: tx.type,
            category: tx.category,
            accountName: tx.account,
            amount: tx.amount,
            note: tx.note,
            imagePath: tx.imagePath,
          );
          await _refresh();
          _showSnack('${tx.category} ${formatRupiah(tx.amount)} tersimpan!');
        },
      ),
    );
  }

  void _openManualSheet() {
    final categories = _budgets.map((e) => e['category'].toString()).toList();
    final accounts = _accounts.map((e) => e['name'].toString()).toList();
    String selType = 'pengeluaran';
    String selCat = categories.isNotEmpty ? categories.first : 'Lainnya';
    String selAcc = accounts.isNotEmpty ? accounts.first : 'Cash';
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String? attachedPath;

    showLiquidGlassSheet(
      context: context,
      theme: widget.theme,
      glassEnabled: widget.glassEnabled,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tambah Transaksi Manual',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: widget.theme.textPrimary),
            ),
            const SizedBox(height: 12),
            GlassSelectorField(
              theme: widget.theme,
              glassEnabled: widget.glassEnabled,
              label: 'Tipe',
              valueText: selType == 'pemasukan' ? 'Pemasukan' : 'Pengeluaran',
              icon: selType == 'pemasukan' ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              onTap: () async {
                final v = await showLiquidGlassPicker<String>(
                  context: ctx,
                  theme: widget.theme,
                  glassEnabled: widget.glassEnabled,
                  title: 'Pilih Tipe',
                  items: const ['pengeluaran', 'pemasukan'],
                  selectedValue: selType,
                  labelBuilder: (e) => e == 'pemasukan' ? 'Pemasukan' : 'Pengeluaran',
                );
                if (v != null) setModal(() => selType = v);
              },
            ),
            const SizedBox(height: 8),
            GlassSelectorField(
              theme: widget.theme,
              glassEnabled: widget.glassEnabled,
              label: 'Kategori',
              valueText: selCat,
              icon: Icons.category_rounded,
              onTap: () async {
                final v = await showLiquidGlassPicker<String>(
                  context: ctx,
                  theme: widget.theme,
                  glassEnabled: widget.glassEnabled,
                  title: 'Pilih Kategori',
                  items: categories,
                  selectedValue: selCat,
                  labelBuilder: (e) => e,
                );
                if (v != null) setModal(() => selCat = v);
              },
            ),
            const SizedBox(height: 8),
            GlassSelectorField(
              theme: widget.theme,
              glassEnabled: widget.glassEnabled,
              label: 'Akun',
              valueText: selAcc,
              icon: Icons.account_balance_wallet_outlined,
              onTap: () async {
                final v = await showLiquidGlassPicker<String>(
                  context: ctx,
                  theme: widget.theme,
                  glassEnabled: widget.glassEnabled,
                  title: 'Pilih Akun',
                  items: accounts,
                  selectedValue: selAcc,
                  labelBuilder: (e) => e,
                );
                if (v != null) setModal(() => selAcc = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amtCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: widget.theme.textPrimary),
              decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: noteCtrl,
              style: TextStyle(color: widget.theme.textPrimary),
              decoration: const InputDecoration(labelText: 'Catatan'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: Icon(attachedPath == null ? Icons.attach_file_rounded : Icons.check_circle_rounded),
              label: Text(attachedPath == null ? 'Lampirkan Foto Bukti (Opsional)' : 'Bukti Terlampir'),
              style: OutlinedButton.styleFrom(
                foregroundColor: widget.theme.textPrimary,
                side: BorderSide(color: widget.theme.glassBorder.withOpacity(0.55)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final p = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 60);
                if (p != null) {
                  final saved = await GeminiService().saveReceiptLocally(File(p.path));
                  setModal(() => attachedPath = saved);
                }
              },
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final amt = parseNominalInput(amtCtrl.text);
                if (amt <= 0) return;
                await DbService.instance.addTransaction(
                  type: selType,
                  category: selCat,
                  accountName: selAcc,
                  amount: amt,
                  note: noteCtrl.text.trim().isEmpty ? selCat : noteCtrl.text.trim(),
                  imagePath: attachedPath,
                );
                await _refresh();
                if (ctx.mounted) Navigator.pop(ctx);
                _showSnack('Transaksi manual tersimpan');
              },
              child: const Text('Simpan Transaksi'),
            ),
          ],
        ),
      ),
    );
  }

  void _openTransferSheet() {
    final names = _accounts.map((e) => e['name'].toString()).toList();
    if (names.length < 2) return;
    String from = names.contains('Bank') ? 'Bank' : names.first;
    String to = names.contains('Cash') ? 'Cash' : names.last;
    if (from == to) to = names.firstWhere((e) => e != from);
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showLiquidGlassSheet(
      context: context,
      theme: widget.theme,
      glassEnabled: widget.glassEnabled,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Alokasi Dana Antar Akun',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: widget.theme.textPrimary),
            ),
            const SizedBox(height: 12),
            GlassSelectorField(
              theme: widget.theme,
              glassEnabled: widget.glassEnabled,
              label: 'Dari Akun',
              valueText: from,
              icon: Icons.call_made_rounded,
              onTap: () async {
                final v = await showLiquidGlassPicker<String>(
                  context: ctx,
                  theme: widget.theme,
                  glassEnabled: widget.glassEnabled,
                  title: 'Pilih Akun Sumber',
                  items: names,
                  selectedValue: from,
                  labelBuilder: (e) => e,
                );
                if (v != null) setModal(() => from = v);
              },
            ),
            const SizedBox(height: 8),
            GlassSelectorField(
              theme: widget.theme,
              glassEnabled: widget.glassEnabled,
              label: 'Ke Akun',
              valueText: to,
              icon: Icons.call_received_rounded,
              onTap: () async {
                final v = await showLiquidGlassPicker<String>(
                  context: ctx,
                  theme: widget.theme,
                  glassEnabled: widget.glassEnabled,
                  title: 'Pilih Akun Tujuan',
                  items: names,
                  selectedValue: to,
                  labelBuilder: (e) => e,
                );
                if (v != null) setModal(() => to = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amtCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: widget.theme.textPrimary),
              decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: noteCtrl,
              style: TextStyle(color: widget.theme.textPrimary),
              decoration: const InputDecoration(labelText: 'Catatan (Opsional)'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const Text('Alokasikan Dana'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final val = parseNominalInput(amtCtrl.text);
                if (val <= 0 || from == to) return;
                await DbService.instance.transferBetweenAccounts(
                  fromAccount: from,
                  toAccount: to,
                  amount: val,
                  note: noteCtrl.text,
                );
                await _refresh();
                if (ctx.mounted) Navigator.pop(ctx);
                _showSnack('Dana dialokasikan: $from -> $to');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openTransactionDetail(Map<String, dynamic> tx) {
    final t = widget.theme;
    final hasImg = tx['image_path'] != null &&
        tx['image_path'].toString().isNotEmpty &&
        File(tx['image_path'].toString()).existsSync();
    final type = tx['type'].toString();
    final amt = (tx['amount'] as num).toDouble();

    showLiquidGlassDialog(
      context: context,
      theme: t,
      glassEnabled: widget.glassEnabled,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                type == 'pemasukan'
                    ? Icons.arrow_downward_rounded
                    : (type == 'transfer' ? Icons.swap_horiz_rounded : Icons.arrow_upward_rounded),
                color: type == 'pemasukan' ? t.incomeColor : (type == 'transfer' ? t.secondary : t.expenseColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tx['category'].toString(),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: t.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(formatRupiah(amt), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: t.primary)),
          const SizedBox(height: 6),
          Text('Akun: ${tx['account_name']}', style: TextStyle(color: t.textSecondary)),
          Text('Catatan: ${tx['note']}', style: TextStyle(color: t.textSecondary)),
          Text('Waktu: ${formatDateShort(tx['date'].toString())}', style: TextStyle(fontSize: 12, color: t.textSecondary)),
          if (hasImg) ...[
            const SizedBox(height: 12),
            Text('Bukti Struk (cubit untuk zoom):', style: TextStyle(fontSize: 12, color: t.textSecondary)),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 220,
                child: InteractiveViewer(
                  child: Image.file(File(tx['image_path'].toString()), fit: BoxFit.contain),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Hapus'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: t.expenseColor,
                    side: BorderSide(color: t.expenseColor.withOpacity(0.6)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    await DbService.instance.deleteTransaction(tx);
                    await _refresh();
                    if (ctx.mounted) Navigator.pop(ctx);
                    _showSnack('Transaksi dihapus & saldo disesuaikan');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTxTile(Map<String, dynamic> tx) {
    final t = widget.theme;
    final type = tx['type'].toString();
    final isIncome = type == 'pemasukan';
    final isTransfer = type == 'transfer';
    final hasImg = tx['image_path'] != null && tx['image_path'].toString().isNotEmpty;
    final accentColor = isIncome ? t.incomeColor : (isTransfer ? t.secondary : t.expenseColor);

    return LiquidGlassCard(
      theme: t,
      glassEnabled: widget.glassEnabled,
      borderRadius: 16,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => _openTransactionDetail(tx),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              hasImg
                  ? Icons.receipt_long_rounded
                  : (isIncome ? Icons.arrow_downward_rounded : (isTransfer ? Icons.swap_horiz_rounded : Icons.arrow_upward_rounded)),
              color: accentColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${tx['category']} • ${tx['note']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary),
                ),
                Text(
                  '${tx['account_name']}${hasImg ? ' • Ada bukti' : ''}',
                  style: TextStyle(fontSize: 12, color: t.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? '+' : (isTransfer ? '' : '-')}${formatRupiah((tx['amount'] as num).toDouble())}',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: accentColor),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    final t = widget.theme;
    final recent = _transactions.take(5).toList();
    return ListView(
      key: const ValueKey('tab_home'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        Row(
          children: [
            LiquidGlassCard(
              theme: t,
              glassEnabled: widget.glassEnabled,
              borderRadius: 16,
              padding: const EdgeInsets.all(10),
              child: Icon(t.appIcon, color: t.primary, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kyy AI • ${t.name}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.secondary),
                  ),
                  Text(
                    'Halo, ${widget.userName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: t.textPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LiquidGlassCard(
          theme: t,
          glassEnabled: widget.glassEnabled,
          borderRadius: 24,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total Saldo', style: TextStyle(fontSize: 13, color: t.textSecondary)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatRupiah(_totalBalance),
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: t.textPrimary),
                ),
              ),
              const SizedBox(height: 14),
              Divider(color: t.glassBorder.withOpacity(0.3), height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.arrow_downward_rounded, color: t.incomeColor, size: 16),
                            const SizedBox(width: 4),
                            Text('Pemasukan', style: TextStyle(fontSize: 12, color: t.incomeColor)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(formatRupiah(_totalIncome), style: TextStyle(fontWeight: FontWeight.bold, color: t.textPrimary)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('Pengeluaran', style: TextStyle(fontSize: 12, color: t.expenseColor)),
                            const SizedBox(width: 4),
                            Icon(Icons.arrow_upward_rounded, color: t.expenseColor, size: 16),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(formatRupiah(_totalExpense), style: TextStyle(fontWeight: FontWeight.bold, color: t.textPrimary)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: LiquidGlassCard(
                theme: t,
                glassEnabled: widget.glassEnabled,
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                onTap: _openAiSheet,
                child: Column(
                  children: [
                    Icon(t.aiIcon, color: t.primary),
                    const SizedBox(height: 4),
                    Text('Kyy AI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textPrimary)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LiquidGlassCard(
                theme: t,
                glassEnabled: widget.glassEnabled,
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                onTap: _openManualSheet,
                child: Column(
                  children: [
                    Icon(Icons.add_circle_outline_rounded, color: t.secondary),
                    const SizedBox(height: 4),
                    Text('Manual', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textPrimary)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LiquidGlassCard(
                theme: t,
                glassEnabled: widget.glassEnabled,
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                onTap: _openTransferSheet,
                child: Column(
                  children: [
                    Icon(Icons.swap_horiz_rounded, color: t.accentSoft),
                    const SizedBox(height: 4),
                    Text('Alokasi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textPrimary)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Saldo Akun', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: t.textPrimary)),
            TextButton.icon(
              onPressed: () {
                final nameCtrl = TextEditingController();
                final balCtrl = TextEditingController(text: '0');
                showLiquidGlassDialog(
                  context: context,
                  theme: t,
                  glassEnabled: widget.glassEnabled,
                  builder: (ctx) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Tambah Akun', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: t.textPrimary)),
                      const SizedBox(height: 10),
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Akun (mis: BCA / DANA)')),
                      const SizedBox(height: 8),
                      TextField(controller: balCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Saldo Awal (Rp)')),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () async {
                          if (nameCtrl.text.trim().isEmpty) return;
                          await DbService.instance.addAccount(nameCtrl.text.trim(), parseNominalInput(balCtrl.text));
                          await _refresh();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Simpan'),
                      ),
                    ],
                  ),
                );
              },
              icon: Icon(Icons.add_rounded, size: 18, color: t.primary),
              label: Text('Akun Baru', style: TextStyle(color: t.primary)),
            ),
          ],
        ),
        ..._accounts.map(
          (a) => LiquidGlassCard(
            theme: t,
            glassEnabled: widget.glassEnabled,
            borderRadius: 14,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.wallet_rounded, color: t.primary, size: 20),
                    const SizedBox(width: 10),
                    Text(a['name'].toString(), style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
                  ],
                ),
                Text(
                  formatRupiah((a['balance'] as num).toDouble()),
                  style: TextStyle(fontWeight: FontWeight.bold, color: t.textPrimary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Transaksi Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: t.textPrimary)),
            TextButton(
              onPressed: () => setState(() => _tab = 1),
              child: Text('Lihat Semua', style: TextStyle(color: t.primary)),
            ),
          ],
        ),
        if (recent.isEmpty)
          LiquidGlassCard(
            theme: t,
            glassEnabled: widget.glassEnabled,
            padding: const EdgeInsets.all(20),
            child: Text(
              'Belum ada transaksi. Tekan tombol Kyy AI di bawah lalu ketik "makan 20k" atau foto struk!',
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textSecondary),
            ),
          )
        else
          ...recent.map(_buildTxTile),
      ],
    );
  }

  Widget _buildHistoryTab() {
    final t = widget.theme;
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = _transactions.where((tx) {
      if (_historyFilter != 'semua' && tx['type'].toString() != _historyFilter) return false;
      if (query.isNotEmpty) {
        final hay = '${tx['category']} ${tx['note']} ${tx['account_name']}'.toLowerCase();
        return hay.contains(query);
      }
      return true;
    }).toList();

    return ListView(
      key: const ValueKey('tab_history'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        Text('Riwayat Transaksi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: t.textPrimary)),
        const SizedBox(height: 12),
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          style: TextStyle(color: t.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Cari catatan, kategori, akun...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['semua', 'pengeluaran', 'pemasukan', 'transfer'].map((f) {
              final active = _historyFilter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f[0].toUpperCase() + f.substring(1)),
                  selected: active,
                  selectedColor: t.primary.withOpacity(0.28),
                  side: BorderSide(color: active ? t.primary : t.glassBorder.withOpacity(0.45)),
                  labelStyle: TextStyle(color: t.textPrimary, fontWeight: active ? FontWeight.bold : FontWeight.normal),
                  onSelected: (_) => setState(() => _historyFilter = f),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          LiquidGlassCard(
            theme: t,
            glassEnabled: widget.glassEnabled,
            padding: const EdgeInsets.all(20),
            child: Text('Tidak ada transaksi yang cocok.', textAlign: TextAlign.center, style: TextStyle(color: t.textSecondary)),
          )
        else
          ...filtered.map(_buildTxTile),
      ],
    );
  }

  Widget _buildBudgetsTab() {
    final t = widget.theme;
    return ListView(
      key: const ValueKey('tab_budgets'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Anggaran Kategori', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: t.textPrimary)),
            IconButton(
              tooltip: 'Reset Terpakai',
              onPressed: () {
                showLiquidGlassDialog(
                  context: context,
                  theme: t,
                  glassEnabled: widget.glassEnabled,
                  builder: (ctx) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Reset Pemakaian Anggaran?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: t.textPrimary)),
                      const SizedBox(height: 8),
                      Text('Semua nilai "Terpakai" akan kembali ke Rp 0,00 untuk bulan baru. Riwayat transaksi tetap aman.', style: TextStyle(color: t.textSecondary)),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal'))),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: () async {
                                await DbService.instance.resetAllBudgetSpent();
                                await _refresh();
                                if (ctx.mounted) Navigator.pop(ctx);
                                _showSnack('Anggaran berhasil direset');
                              },
                              child: const Text('Reset'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
              icon: Icon(Icons.restart_alt_rounded, color: t.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Kategori Anggaran'),
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onPressed: () {
            final catCtrl = TextEditingController();
            final limCtrl = TextEditingController(text: '300000');
            showLiquidGlassDialog(
              context: context,
              theme: t,
              glassEnabled: widget.glassEnabled,
              builder: (ctx) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Kategori Baru', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: t.textPrimary)),
                  const SizedBox(height: 10),
                  TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Nama Kategori')),
                  const SizedBox(height: 8),
                  TextField(controller: limCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Limit Bulanan (Rp)')),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      if (catCtrl.text.trim().isEmpty) return;
                      await DbService.instance.addBudgetCategory(catCtrl.text.trim(), parseNominalInput(limCtrl.text));
                      await _refresh();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Simpan Kategori'),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        ..._budgets.map((b) {
          final limit = (b['limit_amount'] as num).toDouble();
          final spent = (b['spent_amount'] as num).toDouble();
          final sisa = limit - spent;
          final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
          final barColor = ratio >= 0.95 ? t.expenseColor : (ratio >= 0.7 ? Colors.amberAccent : t.primary);

          return LiquidGlassCard(
            theme: t,
            glassEnabled: widget.glassEnabled,
            borderRadius: 18,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(b['category'].toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: t.textPrimary)),
                    IconButton(
                      icon: Icon(Icons.edit_rounded, size: 18, color: t.primary),
                      onPressed: () {
                        final ctrl = TextEditingController(text: limit.toStringAsFixed(0));
                        showLiquidGlassDialog(
                          context: context,
                          theme: t,
                          glassEnabled: widget.glassEnabled,
                          builder: (ctx) => Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Atur Limit ${b['category']}', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: t.textPrimary)),
                              const SizedBox(height: 10),
                              TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Limit (Rp)')),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () async {
                                  await DbService.instance.updateBudgetLimit(
                                    b['category'].toString(),
                                    parseNominalInput(ctrl.text),
                                  );
                                  await _refresh();
                                  if (ctx.mounted) Navigator.pop(ctx);
                                },
                                child: const Text('Simpan'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    color: barColor,
                    backgroundColor: t.glassBorder.withOpacity(0.2),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Terpakai: ${formatRupiah(spent)}', style: TextStyle(fontSize: 11.5, color: t.textSecondary)),
                    Text(
                      limit > 0 ? 'Sisa: ${formatRupiah(sisa)}' : 'Tanpa limit',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: sisa < 0 && limit > 0 ? t.expenseColor : t.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActiveTab() {
    switch (_tab) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildHistoryTab();
      case 2:
        return _buildBudgetsTab();
      case 3:
      default:
        return SettingsTab(
          key: const ValueKey('tab_settings'),
          theme: widget.theme,
          userName: widget.userName,
          animateBg: widget.animateBg,
          floatingIconsEnabled: widget.floatingIconsEnabled,
          animSpeed: widget.animSpeed,
          iconCount: widget.iconCount,
          iconOpacity: widget.iconOpacity,
          iconMotionModeId: widget.iconMotionModeId,
          glassEnabled: widget.glassEnabled,
          glassBlur: widget.glassBlur,
          transitionEnabled: widget.transitionEnabled,
          transitionId: widget.transitionId,
          onThemeChanged: widget.onThemeChanged,
          onTransitionChanged: widget.onTransitionChanged,
          onUserNameChanged: (n) {
            widget.onUserNameChanged(n);
            _showSnack('Nama diperbarui ke $n');
          },
          onAnimateBgChanged: widget.onAnimateBgChanged,
          onFloatingIconsChanged: widget.onFloatingIconsChanged,
          onAnimSpeedChanged: widget.onAnimSpeedChanged,
          onIconCountChanged: widget.onIconCountChanged,
          onIconOpacityChanged: widget.onIconOpacityChanged,
          onIconMotionModeChanged: widget.onIconMotionModeChanged,
          onGlassEnabledChanged: widget.onGlassEnabledChanged,
          onGlassBlurChanged: widget.onGlassBlurChanged,
          onTransitionEnabledChanged: widget.onTransitionEnabledChanged,
          onResetAnimationDefaults: () async {
            await widget.onResetAnimationDefaults();
            _showSnack('Animasi direset ke default tema ${widget.theme.name}');
          },
          onApiSaved: () => _showSnack('Gemini API Key tersimpan'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return ThemeWallpaperBackground(
      theme: t,
      animateBg: widget.animateBg,
      floatingIconsEnabled: widget.floatingIconsEnabled,
      animSpeed: widget.animSpeed,
      iconCount: widget.iconCount,
      iconOpacity: widget.iconOpacity,
      iconMotionModeId: widget.iconMotionModeId,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: widget.transitionEnabled ? 360 : 0),
            transitionBuilder: (child, anim) => buildKyyTransition(
              transitionId: widget.transitionId,
              enabled: widget.transitionEnabled,
              animation: anim,
              child: child,
            ),
            child: _buildActiveTab(),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openAiSheet,
          elevation: 6,
          backgroundColor: t.primary,
          foregroundColor: t.primary.computeLuminance() > 0.55 ? const Color(0xFF101318) : Colors.white,
          icon: Icon(t.aiIcon),
          label: const Text('Kyy AI', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: LiquidGlassCard(
              theme: t,
              glassEnabled: widget.glassEnabled,
              borderRadius: 24,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(0, t.homeIcon, 'Home'),
                  _navItem(1, t.historyIcon, 'Riwayat'),
                  _navItem(2, t.budgetIcon, 'Anggaran'),
                  _navItem(3, t.settingsIcon, 'Settings'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final t = widget.theme;
    final selected = _tab == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? t.primary.withOpacity(0.22) : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: selected ? Border.all(color: t.primary.withOpacity(0.45)) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: selected ? t.primary : t.textSecondary, size: 22),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? t.textPrimary : t.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsTab extends StatefulWidget {
  final KyyTheme theme;
  final String userName;
  final bool animateBg;
  final bool floatingIconsEnabled;
  final double animSpeed;
  final int iconCount;
  final double iconOpacity;
  final String iconMotionModeId;
  final bool glassEnabled;
  final double glassBlur;
  final bool transitionEnabled;
  final String transitionId;
  final ValueChanged<String> onThemeChanged;
  final ValueChanged<String> onTransitionChanged;
  final ValueChanged<String> onUserNameChanged;
  final ValueChanged<bool> onAnimateBgChanged;
  final ValueChanged<bool> onFloatingIconsChanged;
  final ValueChanged<double> onAnimSpeedChanged;
  final ValueChanged<int> onIconCountChanged;
  final ValueChanged<double> onIconOpacityChanged;
  final ValueChanged<String> onIconMotionModeChanged;
  final ValueChanged<bool> onGlassEnabledChanged;
  final ValueChanged<double> onGlassBlurChanged;
  final ValueChanged<bool> onTransitionEnabledChanged;
  final Future<void> Function() onResetAnimationDefaults;
  final VoidCallback onApiSaved;

  const SettingsTab({
    super.key,
    required this.theme,
    required this.userName,
    required this.animateBg,
    required this.floatingIconsEnabled,
    required this.animSpeed,
    required this.iconCount,
    required this.iconOpacity,
    required this.iconMotionModeId,
    required this.glassEnabled,
    required this.glassBlur,
    required this.transitionEnabled,
    required this.transitionId,
    required this.onThemeChanged,
    required this.onTransitionChanged,
    required this.onUserNameChanged,
    required this.onAnimateBgChanged,
    required this.onFloatingIconsChanged,
    required this.onAnimSpeedChanged,
    required this.onIconCountChanged,
    required this.onIconOpacityChanged,
    required this.onIconMotionModeChanged,
    required this.onGlassEnabledChanged,
    required this.onGlassBlurChanged,
    required this.onTransitionEnabledChanged,
    required this.onResetAnimationDefaults,
    required this.onApiSaved,
  });

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  late final TextEditingController _nameCtrl;
  final TextEditingController _apiCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.userName);
  }

  @override
  void didUpdateWidget(covariant SettingsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userName != widget.userName && _nameCtrl.text != widget.userName) {
      _nameCtrl.text = widget.userName;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _apiCtrl.dispose();
    super.dispose();
  }

  Widget _buildSpeedChip(String label, double value) {
    final t = widget.theme;
    final active = (widget.animSpeed - value).abs() < 0.08;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 11, color: t.textPrimary)),
      selected: active,
      selectedColor: t.primary.withOpacity(0.30),
      side: BorderSide(color: active ? t.primary : t.glassBorder.withOpacity(0.4)),
      onSelected: (_) => widget.onAnimSpeedChanged(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final activeTransition = getTransitionById(widget.transitionId);
    final activeMotion = getIconMotionOptionById(widget.iconMotionModeId);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        Text('Pengaturan & Tema', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: t.textPrimary)),
        const SizedBox(height: 12),

        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 122,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: t.primary.withOpacity(0.65), width: 1.5),
            ),
            child: ThemeWallpaperBackground(
              theme: t,
              animateBg: widget.animateBg,
              floatingIconsEnabled: widget.floatingIconsEnabled,
              animSpeed: widget.animSpeed,
              iconCount: widget.iconCount,
              iconOpacity: widget.iconOpacity,
              iconMotionModeId: widget.iconMotionModeId,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: t.glassTint.withOpacity(t.brightness == Brightness.dark ? 0.25 : 0.65),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: t.glassBorder.withOpacity(0.55)),
                          ),
                          child: Text(
                            'LIVE PREVIEW',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: t.textPrimary, letterSpacing: 0.8),
                          ),
                        ),
                        Icon(t.appIcon, color: t.primary, size: 22),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: t.textPrimary)),
                        Text(
                          '${t.motionLabel} • ${widget.animSpeed.toStringAsFixed(1)}x • ${widget.iconCount} ikon',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: t.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        Text(
          '8 Tema Unik (Liquid Glass, Wallpaper & Animasi)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: t.textPrimary),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: kKyyThemes.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.38,
          ),
          itemBuilder: (_, i) {
            final item = kKyyThemes[i];
            final selected = item.id == t.id;
            return InkWell(
              onTap: () => widget.onThemeChanged(item.id),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: item.bgGradient,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? item.primary : Colors.white.withOpacity(0.28),
                    width: selected ? 2.6 : 1.1,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: 0,
                      bottom: 18,
                      child: Icon(
                        item.floatingIconAlt,
                        size: 28,
                        color: item.secondary.withOpacity(0.26),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: item.glassTint.withOpacity(0.26),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(item.appIcon, color: item.primary, size: 18),
                            ),
                            if (selected) Icon(Icons.check_circle_rounded, color: item.primary, size: 20),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: item.textPrimary)),
                            Text(
                              item.motionLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 9.5, color: item.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),

        LiquidGlassCard(
          theme: t,
          glassEnabled: widget.glassEnabled,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.motion_photos_on_rounded, color: t.primary, size: 20),
                        const SizedBox(width: 8),
                        Text('Kontrol Animasi Tema', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: t.textPrimary)),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: widget.onResetAnimationDefaults,
                      icon: Icon(Icons.restart_alt_rounded, size: 16, color: t.secondary),
                      label: Text('Reset', style: TextStyle(fontSize: 12, color: t.secondary)),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                title: Text('Animasi Wallpaper 60 FPS', style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
                subtitle: Text('Nyalakan latar bergerak khusus tema ${t.name}', style: TextStyle(fontSize: 12, color: t.textSecondary)),
                value: widget.animateBg,
                onChanged: widget.onAnimateBgChanged,
              ),
              Divider(height: 1, color: t.glassBorder.withOpacity(0.22)),
              SwitchListTile(
                title: Text('Ikon & Partikel Bergerak', style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
                subtitle: Text('Tampilkan ikon melayang khas setiap tema', style: TextStyle(fontSize: 12, color: t.textSecondary)),
                value: widget.floatingIconsEnabled,
                onChanged: widget.onFloatingIconsChanged,
              ),
              Divider(height: 1, color: t.glassBorder.withOpacity(0.22)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Kecepatan Animasi', style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
                        Text('${widget.animSpeed.toStringAsFixed(1)}x', style: TextStyle(fontWeight: FontWeight.bold, color: t.primary)),
                      ],
                    ),
                    Slider(
                      min: 0.4,
                      max: 2.5,
                      divisions: 21,
                      value: widget.animSpeed.clamp(0.4, 2.5),
                      label: '${widget.animSpeed.toStringAsFixed(1)}x',
                      onChanged: widget.onAnimSpeedChanged,
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _buildSpeedChip('Pelan 0.5x', 0.5),
                        _buildSpeedChip('Normal 1.0x', 1.0),
                        _buildSpeedChip('Cepat 1.6x', 1.6),
                        _buildSpeedChip('Turbo 2.2x', 2.2),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Jumlah Ikon Bergerak', style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
                        Text('${widget.iconCount} ikon', style: TextStyle(fontWeight: FontWeight.bold, color: t.primary)),
                      ],
                    ),
                    Slider(
                      min: 2,
                      max: 16,
                      divisions: 14,
                      value: widget.iconCount.toDouble().clamp(2, 16),
                      label: '${widget.iconCount}',
                      onChanged: widget.floatingIconsEnabled
                          ? (v) => widget.onIconCountChanged(v.round())
                          : null,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Transparansi Ikon', style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
                        Text('${(widget.iconOpacity * 100).round()}%', style: TextStyle(fontWeight: FontWeight.bold, color: t.primary)),
                      ],
                    ),
                    Slider(
                      min: 0.06,
                      max: 0.40,
                      divisions: 17,
                      value: widget.iconOpacity.clamp(0.06, 0.40),
                      label: '${(widget.iconOpacity * 100).round()}%',
                      onChanged: widget.floatingIconsEnabled
                          ? widget.onIconOpacityChanged
                          : null,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: GlassSelectorField(
                  theme: t,
                  glassEnabled: widget.glassEnabled,
                  label: 'Gaya Gerak Ikon Bergerak',
                  valueText: activeMotion.name,
                  icon: activeMotion.icon,
                  onTap: () async {
                    final picked = await showLiquidGlassPicker<KyyIconMotionOption>(
                      context: context,
                      theme: t,
                      glassEnabled: widget.glassEnabled,
                      title: 'Pilih Gaya Gerak Ikon',
                      items: kKyyIconMotionOptions,
                      selectedValue: activeMotion,
                      labelBuilder: (e) => e.name,
                      subtitleBuilder: (e) => e.subtitle,
                      iconBuilder: (e) => e.icon,
                    );
                    if (picked != null) widget.onIconMotionModeChanged(picked.id);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        LiquidGlassCard(
          theme: t,
          glassEnabled: widget.glassEnabled,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                title: Text('Efek Liquid Glass (Kaca Cair)', style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
                subtitle: Text('Blur kaca pada kartu, navigasi, dialog & popup', style: TextStyle(fontSize: 12, color: t.textSecondary)),
                value: widget.glassEnabled,
                onChanged: widget.onGlassEnabledChanged,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tingkat Blur Kaca', style: TextStyle(fontSize: 13, color: t.textSecondary)),
                        Text('${widget.glassBlur.round()} px', style: TextStyle(fontWeight: FontWeight.bold, color: t.primary)),
                      ],
                    ),
                    Slider(
                      min: 6,
                      max: 28,
                      divisions: 22,
                      value: widget.glassBlur.clamp(6, 28),
                      label: '${widget.glassBlur.round()} px',
                      onChanged: widget.glassEnabled ? widget.onGlassBlurChanged : null,
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: t.glassBorder.withOpacity(0.22)),
              SwitchListTile(
                title: Text('Efek Transisi Halaman', style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
                subtitle: Text('Gaya aktif: ${activeTransition.name}', style: TextStyle(fontSize: 12, color: t.textSecondary)),
                value: widget.transitionEnabled,
                onChanged: widget.onTransitionEnabledChanged,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: GlassSelectorField(
                  theme: t,
                  glassEnabled: widget.glassEnabled,
                  label: 'Pilih 8 Efek Transisi Halaman',
                  valueText: '${activeTransition.name} — ${activeTransition.subtitle}',
                  icon: activeTransition.icon,
                  onTap: () async {
                    final picked = await showLiquidGlassPicker<KyyTransitionOption>(
                      context: context,
                      theme: t,
                      glassEnabled: widget.glassEnabled,
                      title: 'Pilih Efek Transisi (8 Gaya)',
                      items: kKyyTransitions,
                      selectedValue: activeTransition,
                      labelBuilder: (e) => e.name,
                      subtitleBuilder: (e) => e.subtitle,
                      iconBuilder: (e) => e.icon,
                    );
                    if (picked != null) widget.onTransitionChanged(picked.id);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        LiquidGlassCard(
          theme: t,
          glassEnabled: widget.glassEnabled,
          borderRadius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Profil & API AI', style: TextStyle(fontWeight: FontWeight.bold, color: t.textPrimary)),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                style: TextStyle(color: t.textPrimary),
                decoration: const InputDecoration(labelText: 'Nama Tampilan (muncul di Home)'),
                onSubmitted: widget.onUserNameChanged,
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => widget.onUserNameChanged(_nameCtrl.text),
                child: const Text('Simpan Nama'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _apiCtrl,
                obscureText: true,
                style: TextStyle(color: t.textPrimary),
                decoration: const InputDecoration(labelText: 'Override Gemini API Key (Opsional)'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: t.textPrimary,
                  side: BorderSide(color: t.glassBorder.withOpacity(0.55)),
                ),
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('gemini_api_key', _apiCtrl.text.trim());
                  _apiCtrl.clear();
                  widget.onApiSaved();
                },
                child: const Text('Simpan API Key'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

extension on KyyTheme {
  Color surfaceColorFallback() => brightness == Brightness.dark
      ? const Color(0xFF1F2633)
      : const Color(0xFFFFFFFF);
}
