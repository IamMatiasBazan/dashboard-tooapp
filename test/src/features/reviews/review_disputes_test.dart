import 'package:dashboard_tooapp/src/core/network/api_client.dart';
import 'package:dashboard_tooapp/src/features/reviews/presentation/reviews_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/fake_api.dart';

void main() {
  testWidgets('lists disputes with the authorized filter', (tester) async {
    final api = fakeApiClient((request) {
      expect(request.path, '/admin/reviews');
      expect(request.queryParameters['dispute'], 'true');
      return fakeJsonResponse(request, {
        'total': 1,
        'data': [
          {
            'id': 'review',
            'direction': 'PROVIDER_TO_CLIENT',
            'visibility': 'VISIBLE',
            'rating': 4,
            'comment': 'Comentario',
            'createdAt': '2026-12-28T12:00:00Z',
            'author': {
              'id': 'provider',
              'firstName': 'Ana',
              'lastName': 'Pérez',
            },
            'target': {'id': 'client', 'firstName': 'Luis', 'lastName': 'Paz'},
          },
        ],
      });
    });
    await tester.pumpWidget(
      Provider<ApiClient>.value(
        value: api,
        child: const MaterialApp(home: ReviewDisputesPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reseñas en desacuerdo'), findsOneWidget);
    expect(find.text('Ana Pérez · 4/5'), findsOneWidget);
    expect(find.textContaining('Cliente: Luis Paz'), findsOneWidget);
  });
}
