import 'package:flutter/services.dart';

String formatAdminAmount(int amount) {
  final digits = amount.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return amount < 0 ? '-$digits' : digits;
}

String formatAdminMoneyMinor(int minor, String currency) {
  final absolute = minor.abs();
  final whole = formatAdminAmount(absolute ~/ 100);
  final cents = (absolute % 100).toString().padLeft(2, '0');
  return '${minor < 0 ? '-' : ''}$currency $whole,$cents';
}

int? parseAdminAmount(String value) => int.tryParse(value.replaceAll('.', ''));

class AdminAmountFormatter extends TextInputFormatter {
  const AdminAmountFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (RegExp(r'[^0-9.]').hasMatch(newValue.text)) return oldValue;
    final amount = parseAdminAmount(newValue.text);
    final text = amount == null ? '' : formatAdminAmount(amount);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
