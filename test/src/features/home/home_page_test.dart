import 'dart:async';

import 'package:dashboard_tooapp/src/core/network/api_client.dart';
import 'package:dashboard_tooapp/src/core/session/session_controller.dart';
import 'package:dashboard_tooapp/src/features/home/presentation/home_page.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../support/fake_api.dart';

Map<String, Object?> _summary({
  int providers = 4,
  int reviews = 3,
  int contacts = 2,
}) => {
  'generatedAt': '2026-11-23T12:00:00.000Z',
  'period': {
    'days': 7,
    'startsAt': '2026-11-16T12:00:00.000Z',
    'endsAt': '2026-11-23T12:00:00.000Z',
  },
  'totals': {
    'registeredUsers': 120,
    'activeProviders': 30,
    'publishedServices': 99,
  },
  'pending': {
    'providersToVerify': providers,
    'reportedReviews': reviews,
    'contactRequests': contacts,
  },
  'growth': {'newUsers': 8, 'newProviders': 2},
};

class _TestSession extends AdminSession {
  _TestSession(super.api);

  bool expired = false;

  @override
  String? get displayName => 'Admin';

  @override
  void expire() {
    expired = true;
    super.expire();
  }
}

Future<void> _pumpHome(
  WidgetTester tester,
  ApiClient api, {
  GoRouter? router,
  _TestSession? session,
  Size size = const Size(1280, 1000),
  double? contentWidth,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  router ??= GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => contentWidth == null
            ? const HomePage()
            : Center(
                child: SizedBox(width: contentWidth, child: const HomePage()),
              ),
      ),
      GoRoute(
        path: '/accounts',
        builder: (context, state) =>
            Text('Accounts type: ${state.uri.queryParameters['accountType']}'),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const Text('Reports destination'),
      ),
      GoRoute(
        path: '/contacts',
        builder: (context, state) => const Text('Contacts destination'),
      ),
    ],
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider<AdminSession>.value(
          value: session ?? _TestSession(api),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows actionable pending cards before supported metrics', (
    tester,
  ) async {
    final requests = <RequestOptions>[];
    final api = fakeApiClient((request) {
      requests.add(request);
      return fakeJsonResponse(request, apiEnvelope(_summary()));
    });
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomePage()),
        GoRoute(
          path: '/accounts',
          builder: (context, state) => Text(
            'Accounts type: ${state.uri.queryParameters['accountType']}',
          ),
        ),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const Text('Reports destination'),
        ),
        GoRoute(
          path: '/contacts',
          builder: (context, state) => const Text('Contacts destination'),
        ),
      ],
    );

    await _pumpHome(tester, api, router: router);

    final pendingTitle = tester.getTopLeft(
      find.text('Pendientes por resolver'),
    );
    final metricsTitle = tester.getTopLeft(find.text('Métricas generales'));
    expect(pendingTitle.dy, lessThan(metricsTitle.dy));
    expect(find.text('Prestadores por verificar'), findsOneWidget);
    expect(find.text('Reseñas reportadas'), findsOneWidget);
    expect(find.text('Contactos pendientes'), findsOneWidget);
    expect(find.text('99'), findsNothing);
    expect(requests.single.uri.path, '/admin/dashboard/summary');

    await tester.tap(find.text('Prestadores por verificar'));
    await tester.pumpAndSettle();
    expect(find.text('Accounts type: PROVIDER'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reseñas reportadas'));
    await tester.pumpAndSettle();
    expect(find.text('Reports destination'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contactos pendientes'));
    await tester.pumpAndSettle();
    expect(find.text('Contacts destination'), findsOneWidget);
    router.dispose();
  });

  testWidgets('shows confirmed zero counts as an empty pending state', (
    tester,
  ) async {
    final api = fakeApiClient(
      (request) => fakeJsonResponse(
        request,
        apiEnvelope(_summary(providers: 0, reviews: 0, contacts: 0)),
      ),
    );
    await _pumpHome(tester, api);
    expect(find.text('No hay pendientes por resolver.'), findsOneWidget);
    expect(find.text('Servicios publicados'), findsNothing);
  });

  testWidgets('shows an explicit denied state for HTTP 403', (tester) async {
    final api = fakeApiClient(
      (request) => fakeJsonResponse(
        request,
        apiError('FORBIDDEN', 'No permitido'),
        statusCode: 403,
      ),
    );
    await _pumpHome(tester, api);
    expect(find.text('Acceso denegado'), findsOneWidget);
    expect(find.text('No hay pendientes por resolver.'), findsNothing);
  });

  testWidgets('shows loading while the summary request is pending', (
    tester,
  ) async {
    final response = Completer<Response<Object?>>();
    final api = fakeApiClient((request) => response.future);
    await _pumpHome(tester, api, settle: false);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete(
      fakeJsonResponse(
        RequestOptions(path: '/admin/dashboard/summary'),
        apiEnvelope(_summary()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pendientes por resolver'), findsOneWidget);
  });

  testWidgets('expires the session when the summary returns HTTP 401', (
    tester,
  ) async {
    final api = fakeApiClient(
      (request) => fakeJsonResponse(
        request,
        apiError('UNAUTHORIZED', 'No autorizado'),
        statusCode: 401,
      ),
    );
    final session = _TestSession(api);
    await _pumpHome(tester, api, session: session);
    expect(session.expired, isTrue);
    expect(find.text('Acceso denegado'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('shows a retryable error without inventing pending counts', (
    tester,
  ) async {
    var attempts = 0;
    final api = fakeApiClient((request) {
      attempts++;
      if (attempts == 1) {
        return fakeJsonResponse(
          request,
          apiError('UNAVAILABLE', 'Temporalmente no disponible'),
          statusCode: 503,
        );
      }
      return fakeJsonResponse(request, apiEnvelope(_summary()));
    });
    await _pumpHome(tester, api);
    expect(find.text('No se pudo cargar el resumen.'), findsOneWidget);
    expect(find.text('Prestadores por verificar'), findsNothing);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('Prestadores por verificar'), findsOneWidget);
  });

  testWidgets(
    'keeps the operational cards operable and reflows at viewport breakpoints',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final api = fakeApiClient(
        (request) => fakeJsonResponse(request, apiEnvelope(_summary())),
      );

      Future<double> topFor(String label) async => tester
          .getTopLeft(
            find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
          )
          .dy;

      await _pumpHome(
        tester,
        api,
        size: const Size(767, 1000),
        contentWidth: 700,
      );
      final narrowProvider = await topFor('Prestadores por verificar');
      expect(await topFor('Reseñas reportadas'), greaterThan(narrowProvider));
      expect(
        find.bySemanticsLabel(RegExp('Prestadores por verificar: 4')),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(FocusManager.instance.primaryFocus, isNotNull);

      await _pumpHome(
        tester,
        api,
        size: const Size(768, 1000),
        contentWidth: 700,
      );
      expect(
        await topFor('Reseñas reportadas'),
        await topFor('Prestadores por verificar'),
      );
      expect(
        await topFor('Contactos pendientes'),
        greaterThan(await topFor('Prestadores por verificar')),
      );

      await _pumpHome(
        tester,
        api,
        size: const Size(1199, 1000),
        contentWidth: 1000,
      );
      expect(
        await topFor('Reseñas reportadas'),
        await topFor('Prestadores por verificar'),
      );
      expect(
        await topFor('Contactos pendientes'),
        greaterThan(await topFor('Prestadores por verificar')),
      );

      await _pumpHome(
        tester,
        api,
        size: const Size(1200, 1000),
        contentWidth: 1000,
      );
      expect(
        await topFor('Reseñas reportadas'),
        await topFor('Prestadores por verificar'),
      );
      expect(
        await topFor('Contactos pendientes'),
        await topFor('Prestadores por verificar'),
      );
      semantics.dispose();
    },
  );
}
