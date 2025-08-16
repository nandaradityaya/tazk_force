import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class ThousandSeparatorFormatter extends TextInputFormatter {
  final NumberFormat _currencyFormat =
      NumberFormat("#,##0", "id_ID"); // Format sesuai dengan ID locale

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Hanya biarkan angka (hapus semua non-numeric character)
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (newText.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Formatkan angka dengan pemisah ribuan
    final formattedText = _currencyFormat.format(int.parse(newText));

    // Menampilkan hasil format di TextFormField
    return newValue.copyWith(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}
