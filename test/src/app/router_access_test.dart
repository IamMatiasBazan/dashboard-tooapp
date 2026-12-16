import 'package:dashboard_tooapp/src/app/router/admin_router.dart';
import 'package:dashboard_tooapp/src/core/network/api_client.dart';
import 'package:dashboard_tooapp/src/core/session/session_controller.dart';

import '../../support/fake_api.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _TestAdminSession extends AdminSession {
  _TestAdminSession(super.api);
  bool _authenticated = false;

  @override
  bool get isChecking => false;

  @override
  bool get isAuthenticated => _authenticated;

  @override
  Future<bool> login(String email, String password) async {
    _authenticated = true;
    notifyListeners();
    return true;
  }

  @override
  Future<void> logout() async {
    _authenticated = false;
    notifyListeners();
  }

  @override
  void expire() {
    _authenticated = false;
    notifyListeners();
  }
}

ApiClient _routerApi(List<String?> accountTypes) => fakeApiClient((request) {
  if (request.uri.path == '/admin/accounts') {
    accountTypes.add(request.queryParameters['accountType']?.toString());
    return fakeJsonResponse(request, {
      'data': <Object?>[],
      'total': 0,
      'page': 1,
      'limit': 20,
    });
  }
  if (request.uri.path == '/localities' ||
      request.uri.path == '/admin/categories') {
    return fakeJsonResponse(request, apiEnvelope(<Object?>[]));
  }
  return fakeJsonResponse(
    request,
    apiError('UNAUTHORIZED', 'Sesión ausente'),
    statusCode: 401,
  );
});

void main() {
  testWidgets('redirects protected routes and clears content after logout', (
    tester,
  ) async {
    final accountTypes = <String?>[];
    final api = _routerApi(accountTypes);
    final session = _TestAdminSession(api);
    final router = createAdminRouter(session);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: api),
          ChangeNotifierProvider<AdminSession>.value(value: session),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/accounts');
    await tester.pumpAndSettle();
    expect(find.text('Administración'), findsOneWidget);
    expect(find.text('Usuarios y prestadores'), findsNothing);

    expect(await session.login('ada@example.test', 'password123'), isTrue);
    router.go('/accounts?accountType=PROVIDER');
    await tester.pumpAndSettle();
    expect(find.text('Usuarios y prestadores'), findsWidgets);
    expect(accountTypes, contains('PROVIDER'));

    await session.logout();
    await tester.pumpAndSettle();
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.text('Usuarios y prestadores'), findsNothing);

    expect(await session.login('ada@example.test', 'password123'), isTrue);
    router.go('/accounts');
    await tester.pumpAndSettle();
    session.expire();
    await tester.pumpAndSettle();
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.text('Usuarios y prestadores'), findsNothing);
    router.dispose();
  });
}
