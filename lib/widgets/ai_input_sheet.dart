import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/gemini_service.dart';
import '../themes/app_theme.dart';
import '../utils/currency_format.dart';
import 'liquid_glass_ui.dart';

class AiInputSheetContent extends StatefulWidget {
  final KyyTheme theme;
  final bool glassEnabled;
  final List<String> categories;
  final List<String> accounts;
  final Future<void> Function(AiParsedTransaction tx) onSave;

  const AiInputSheetContent({
    super.key,
    required this.theme,
    required this.glassEnabled,
    required this.categories,
    required this.accounts,
    required this.onSave,
  });

  @override
  State<AiInputSheetContent> createState() => _AiInputSheetContentState();
}

class _AiInputSheetContentState extends State<AiInputSheetContent> {
  static const String _autoCategory = 'Otomatis (AI)';
  static const String _prefsKeyCategories = 'kyy_custom_categories_v1';

  final _textCtrl = TextEditingController();
  final _nominalCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _gemini = GeminiService();
  final _picker = ImagePicker();

  bool _loading = false;
  String? _error;
  AiParsedTransaction? _preview;

  List<String> _categories = [];
  String _selType = 'pengeluaran';
  String _preferredCategory = _autoCategory;
  late String _selCategory;
  late String _selAccount;

  @override
  void initState() {
    super.initState();
    _categories = List<String>.from(widget.categories);
    if (_categories.isEmpty) _categories = ['Makan', 'Transport', 'Belanja', 'Lainnya'];
    _selCategory = _categories.first;
    _selAccount = widget.accounts.isNotEmpty ? widget.accounts.first : 'Cash';
    _loadSavedCategories();
  }

  Future<void> _loadSavedCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_prefsKeyCategories);
    if (saved != null && saved.isNotEmpty && mounted) {
      setState(() {
        _categories = saved;
        if (!_categories.contains(_selCategory)) {
          _selCategory = _categories.first;
        }
        if (_preferredCategory != _autoCategory && !_categories.contains(_preferredCategory)) {
          _preferredCategory = _autoCategory;
        }
      });
    }
  }

  Future<void> _saveCategories() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKeyCategories, _categories);
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _nominalCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String _typeLabel(String v) {
    if (v == 'pemasukan') return 'Pemasukan';
    if (v == 'anggaran') return 'Anggaran';
    return 'Pengeluaran';
  }

  IconData _typeIcon(String v) {
    if (v == 'pemasukan') return Icons.arrow_downward_rounded;
    if (v == 'anggaran') return Icons.pie_chart_rounded;
    return Icons.arrow_upward_rounded;
  }

  Future<void> _openManageCategories() async {
    final t = widget.theme;
    final addCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> addCategory() async {
              final name = addCtrl.text.trim();
              if (name.isEmpty) return;
              if (_categories.any((c) => c.toLowerCase() == name.toLowerCase())) {
                addCtrl.clear();
                return;
              }
              setState(() => _categories.add(name));
              setModalState(() {});
              addCtrl.clear();
              await _saveCategories();
            }

            Future<void> editCategory(int index) async {
              final oldName = _categories[index];
              final editCtrl = TextEditingController(text: oldName);
              final newName = await showDialog<String>(
                context: ctx,
                builder: (dCtx) => AlertDialog(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  title: Text('Edit Kategori', style: TextStyle(color: t.textPrimary)),
                  content: TextField(
                    controller: editCtrl,
                    autofocus: true,
                    style: TextStyle(color: t.textPrimary),
                    decoration: const InputDecoration(hintText: 'Nama kategori baru'),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dCtx),
                      child: const Text('Batal'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dCtx, editCtrl.text.trim()),
                      child: const Text('Simpan'),
                    ),
                  ],
                ),
              );
              if (newName == null || newName.isEmpty || newName == oldName) return;
              setState(() {
                _categories[index] = newName;
                if (_selCategory == oldName) _selCategory = newName;
                if (_preferredCategory == oldName) _preferredCategory = newName;
              });
              setModalState(() {});
              await _saveCategories();
            }

            Future<void> deleteCategory(int index) async {
              if (_categories.length <= 1) return;
              final removed = _categories[index];
              setState(() {
                _categories.removeAt(index);
                if (_selCategory == removed) _selCategory = _categories.first;
                if (_preferredCategory == removed) _preferredCategory = _autoCategory;
              });
              setModalState(() {});
              await _saveCategories();
            }

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border.all(color: t.glassBorder.withOpacity(0.4)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Kelola Kategori',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: addCtrl,
                            style: TextStyle(color: t.textPrimary),
                            decoration: const InputDecoration(
                              hintText: 'Tambah kategori baru...',
                              isDense: true,
                            ),
                            onSubmitted: (_) => addCategory(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: addCategory,
                          child: const Text('Tambah'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: t.glassBorder.withOpacity(0.25),
                        ),
                        itemBuilder: (_, i) {
                          final cat = _categories[i];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.label_outline_rounded, color: t.primary),
                            title: Text(cat, style: TextStyle(color: t.textPrimary)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit_rounded, size: 19, color: t.textSecondary),
                                  onPressed: () => editCategory(i),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                    color: _categories.length > 1
                                        ? t.expenseColor
                                        : t.textSecondary.withOpacity(0.35),
                                  ),
                                  onPressed: _categories.length > 1 ? () => deleteCategory(i) : null,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _applyPreview(AiParsedTransaction res) {
    setState(() {
      _preview = res;
      _selType = res.type;
      if (_preferredCategory != _autoCategory && _categories.contains(_preferredCategory)) {
        _selCategory = _preferredCategory;
      } else {
        _selCategory = _categories.contains(res.category)
            ? res.category
            : (_categories.contains('Lainnya') ? 'Lainnya' : _categories.first);
      }
      _selAccount = widget.accounts.contains(res.account)
          ? res.account
          : (widget.accounts.isNotEmpty ? widget.accounts.first : 'Cash');
      _nominalCtrl.text = res.amount.toStringAsFixed(0);
      _noteCtrl.text = res.note;
      _error = null;
    });
  }

  Future<void> _submitText() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Ketik transaksi dulu, contoh: makan 20k');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _gemini.parseText(text, _categories, widget.accounts);
      _applyPreview(res);
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickReceipt(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 60,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (picked == null) return;
      setState(() {
        _loading = true;
        _error = null;
      });
      final res = await _gemini.parseReceipt(
        File(picked.path),
        _categories,
        widget.accounts,
      );
      _applyPreview(res);
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmSave() async {
    final amt = parseNominalInput(_nominalCtrl.text);
    if (amt <= 0) {
      setState(() => _error = 'Nominal harus lebih dari 0');
      return;
    }
    await widget.onSave(
      AiParsedTransaction(
        type: _selType,
        category: _selCategory,
        account: _selAccount,
        amount: amt,
        note: _noteCtrl.text.trim().isEmpty ? _selCategory : _noteCtrl.text.trim(),
        imagePath: _preview?.imagePath,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final preCategoryOptions = [_autoCategory, ..._categories];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(t.aiIcon, color: t.primary),
            const SizedBox(width: 8),
            Text(
              _preview == null ? 'Kyy AI Input Cepat' : 'Konfirmasi Hasil AI',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: t.textPrimary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_error != null) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.expenseColor.withOpacity(0.16),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.expenseColor.withOpacity(0.5)),
            ),
            child: Text(_error!, style: TextStyle(color: t.expenseColor, fontSize: 13)),
          ),
          const SizedBox(height: 10),
        ],
        if (_loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                CircularProgressIndicator(color: t.primary),
                const SizedBox(height: 10),
                Text('AI sedang membaca...', style: TextStyle(color: t.textSecondary)),
              ],
            ),
          )
        else if (_preview == null) ...[
          TextField(
            controller: _textCtrl,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _submitText(),
            style: TextStyle(color: t.textPrimary),
            decoration: const InputDecoration(
              hintText: 'Contoh: "makan 20k" atau "gaji 3jt bank"',
              prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: ['makan 20k', 'bensin 30rb cash', 'kopi 18k e-wallet', 'gaji 2jt bank']
                .map((sample) => ActionChip(
                      label: Text(sample, style: TextStyle(fontSize: 11, color: t.textPrimary)),
                      backgroundColor: t.glassTint.withOpacity(0.14),
                      side: BorderSide(color: t.glassBorder.withOpacity(0.4)),
                      onPressed: () {
                        _textCtrl.text = sample;
                      },
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GlassSelectorField(
                  theme: t,
                  glassEnabled: widget.glassEnabled,
                  label: 'Kategori Anggaran (Opsional)',
                  valueText: _preferredCategory,
                  icon: Icons.category_rounded,
                  onTap: () async {
                    final picked = await showLiquidGlassPicker<String>(
                      context: context,
                      theme: t,
                      glassEnabled: widget.glassEnabled,
                      title: 'Pilih Kategori Anggaran',
                      items: preCategoryOptions,
                      selectedValue: _preferredCategory,
                      labelBuilder: (v) => v,
                      iconBuilder: (v) =>
                          v == _autoCategory ? t.aiIcon : Icons.label_outline_rounded,
                    );
                    if (picked != null) setState(() => _preferredCategory = picked);
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Kelola Kategori',
                icon: const Icon(Icons.edit_note_rounded),
                onPressed: _openManageCategories,
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: Icon(t.aiIcon),
            label: const Text('Analisis Teks dengan AI'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: _submitText,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Foto Struk'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: t.textPrimary,
                    side: BorderSide(color: t.glassBorder.withOpacity(0.6)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => _pickReceipt(ImageSource.camera),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Galeri'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: t.textPrimary,
                    side: BorderSide(color: t.glassBorder.withOpacity(0.6)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => _pickReceipt(ImageSource.gallery),
                ),
              ),
            ],
          ),
        ] else ...[
          if (_preview!.imagePath != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(_preview!.imagePath!),
                height: 130,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 10),
          ],
          GlassSelectorField(
            theme: t,
            glassEnabled: widget.glassEnabled,
            label: 'Tipe Transaksi',
            valueText: _typeLabel(_selType),
            icon: _typeIcon(_selType),
            onTap: () async {
              final picked = await showLiquidGlassPicker<String>(
                context: context,
                theme: t,
                glassEnabled: widget.glassEnabled,
                title: 'Pilih Tipe',
                items: const ['pengeluaran', 'pemasukan', 'anggaran'],
                selectedValue: _selType,
                labelBuilder: _typeLabel,
                iconBuilder: _typeIcon,
              );
              if (picked != null) setState(() => _selType = picked);
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GlassSelectorField(
                  theme: t,
                  glassEnabled: widget.glassEnabled,
                  label: 'Kategori (terhubung ke Anggaran)',
                  valueText: _selCategory,
                  icon: Icons.category_rounded,
                  onTap: () async {
                    final picked = await showLiquidGlassPicker<String>(
                      context: context,
                      theme: t,
                      glassEnabled: widget.glassEnabled,
                      title: 'Pilih Kategori',
                      items: _categories,
                      selectedValue: _selCategory,
                      labelBuilder: (v) => v,
                      iconBuilder: (_) => Icons.label_outline_rounded,
                    );
                    if (picked != null) setState(() => _selCategory = picked);
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Kelola Kategori',
                icon: const Icon(Icons.edit_note_rounded),
                onPressed: _openManageCategories,
              ),
            ],
          ),
          const SizedBox(height: 8),
          GlassSelectorField(
            theme: t,
            glassEnabled: widget.glassEnabled,
            label: 'Akun',
            valueText: _selAccount,
            icon: Icons.account_balance_wallet_outlined,
            onTap: () async {
              final picked = await showLiquidGlassPicker<String>(
                context: context,
                theme: t,
                glassEnabled: widget.glassEnabled,
                title: 'Pilih Akun',
                items: widget.accounts,
                selectedValue: _selAccount,
                labelBuilder: (v) => v,
                iconBuilder: (_) => Icons.wallet_rounded,
              );
              if (picked != null) setState(() => _selAccount = picked);
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nominalCtrl,
            keyboardType: TextInputType.number,
            style: TextStyle(color: t.textPrimary),
            decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteCtrl,
            style: TextStyle(color: t.textPrimary),
            decoration: const InputDecoration(labelText: 'Catatan / Nama Toko'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: t.textPrimary,
                    side: BorderSide(color: t.glassBorder.withOpacity(0.55)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: () => setState(() => _preview = null),
                  child: const Text('Ulangi'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Simpan Transaksi'),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: _confirmSave,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
