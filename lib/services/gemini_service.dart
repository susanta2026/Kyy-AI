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

  Future<String> _getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('gemini_api_key')?.trim() ?? '';
    return saved.isNotEmpty ? saved : _envApiKey;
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
Kamu adalah asisten keuangan Kyy AI. Balas HANYA dengan 1 objek JSON valid tanpa teks tambahan atau markdown.
Aturan:
- "tipe": "pengeluaran" atau "pemasukan"
- "kategori": pilih paling cocok dari [${categories.join(', ')}]. Jika ragu pilih "Lainnya".
- "akun": pilih dari [${accounts.join(', ')}]. Jika tidak disebut gunakan "Cash".
- "nominal": angka bulat murni tanpa titik/koma/Rp (contoh: 20k = 20000, 1,5jt = 1500000, 35rb = 35000).
- "catatan": ringkasan singkat (nama toko / barang / deskripsi).
Contoh: {"tipe":"pengeluaran","kategori":"Makan","akun":"Cash","nominal":20000,"catatan":"Makan siang"}
''';

  Future<AiParsedTransaction> parseText(
    String input,
    List<String> categories,
    List<String> accounts,
  ) async {
    final key = await _getApiKey();
    if (key.isEmpty) {
      throw Exception('Gemini API Key belum diatur. Isi di menu Settings atau GitHub Secrets.');
    }
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=$key',
    );
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': '${_prompt(categories, accounts)}\nInput pengguna: "$input"'}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.1,
          'responseMimeType': 'application/json',
        },
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal menghubungi Gemini (${res.statusCode}). Pastikan API key valid & ada koneksi internet.');
    }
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
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=$key',
    );
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text': '${_prompt(categories, accounts)}\nBaca total harga akhir, nama toko/item, dan tentukan kategori yang paling sesuai dari foto struk ini.'
              },
              {
                'inline_data': {'mime_type': 'image/jpeg', 'data': b64}
              },
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.1,
          'responseMimeType': 'application/json',
        },
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal membaca foto struk (${res.statusCode}). Coba foto ulang yang lebih jelas.');
    }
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
    final safeType = rawType.contains('masuk') ? 'pemasukan' : 'pengeluaran';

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
