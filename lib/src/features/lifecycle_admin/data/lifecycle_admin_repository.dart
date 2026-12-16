import '../../../core/network/api_client.dart';
import '../models/lifecycle_admin.dart';

class LifecycleAdminRepository {
  LifecycleAdminRepository(this._api);
  final ApiClient _api;
  Future<LifecycleSettings> settings() async =>
      LifecycleSettings.fromJson(await _api.getData('/admin/settings'));
  Future<LifecycleSettings> saveSettings(
    LifecycleSettings settings,
    String command,
    String reason,
  ) async => LifecycleSettings.fromJson(
    await _api.patchData(
      '/admin/settings',
      body: settings.command(command, reason),
    ),
  );
  Future<void> saveCategoryLimit(int limit, String command, String reason) async {
    await _api.patchData('/admin/settings', body: {
      'commandId': command, 'maxSecondaryCategories': limit, 'reason': reason,
    });
  }
  Future<LifecyclePaymentPage> payments(int page) async =>
      LifecyclePaymentPage.fromJson(
        await _api.getData(
          '/admin/payments',
          query: {'page': page, 'limit': 20},
        ),
      );

  Future<void> extendTrial(
    String profileId,
    DateTime date,
    String command,
    String reason,
  ) async {
    await _api.postData(
      '/admin/providers/$profileId/trial-extension',
      body: {
        'commandId': command,
        'newEndsAt': date.toUtc().toIso8601String(),
        'reason': reason,
      },
    );
  }
}
