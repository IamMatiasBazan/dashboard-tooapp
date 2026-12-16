import 'package:flutter_test/flutter_test.dart';
import 'package:dashboard_tooapp/src/features/providers/models/admin_provider.dart';

void main() {
  test('maps provider and related data without requiring sensitive fields', () {
    final provider = AdminProvider.fromJson({
      'id': 'provider-id',
      'isAvailable': false,
      'experienceYears': 5,
      'primaryCategory': {'id': 'category-id', 'name': 'Plomería'},
      'secondaryCategories': [
        {
          'category': {'id': 'secondary-id', 'name': 'Gasista'},
        },
      ],
      'user': {
        'id': 'user-id',
        'firstName': 'Ada',
        'lastName': 'Lovelace',
        'phone': '+541100000000',
        'email': 'ada@example.test',
        'isAccountActive': true,
        'locality': {'id': 'locality-id', 'name': 'Moreno'},
      },
    });

    expect(provider.fullName, 'Ada Lovelace');
    expect(provider.primaryCategory?.name, 'Plomería');
    expect(provider.secondaryCategories.single.name, 'Gasista');
    expect(provider.isAvailable, isFalse);
    expect(provider.isAccountActive, isTrue);
    expect(provider.locality?.name, 'Moreno');
  });

}
