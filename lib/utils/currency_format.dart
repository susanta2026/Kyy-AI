import 'package:intl/intl.dart';

String formatRupiah(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 2,
  );
  return formatter.format(amount);
}

String formatDateShort(String isoDate) {
  try {
    final dt = DateTime.parse(isoDate).toLocal();
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dt);
  } catch (_) {
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoDate;
    }
  }
}

double parseNominalInput(String raw) {
  final cleaned = raw
      .replaceAll('Rp', '')
      .replaceAll('rp', '')
      .replaceAll(' ', '')
      .replaceAll('.', '')
      .replaceAll(',', '.');
  return double.tryParse(cleaned) ?? 0.0;
}
