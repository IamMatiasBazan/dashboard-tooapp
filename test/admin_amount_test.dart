import 'package:flutter_test/flutter_test.dart';
import 'package:dashboard_tooapp/src/core/utils/admin_amount.dart';

void main() {
  test('formats Argentine amounts and preserves minor units', () {
    expect(formatAdminAmount(25000), '25.000');
    expect(formatAdminAmount(0), '0');
    expect(formatAdminMoneyMinor(2500050, 'ARS'), 'ARS 25.000,50');
    expect(parseAdminAmount('25.000'), 25000);
  });
}
