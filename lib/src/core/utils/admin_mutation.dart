enum AdminMutationStatus {
  saving,
  refreshingAfterSave,
  savedAndRefreshed,
  savedRefreshFailed,
  saveFailed,
  alreadyRunning,
}

class AdminMutationResult {
  const AdminMutationResult._(this.status, {this.error});

  final AdminMutationStatus status;
  final Object? error;

  bool get confirmed => status == AdminMutationStatus.savedAndRefreshed;
  bool get saved =>
      status == AdminMutationStatus.savedAndRefreshed ||
      status == AdminMutationStatus.savedRefreshFailed;
}

/// Runs a server write followed by a fresh read, keeping the outcomes distinct.
class AdminMutationRunner {
  bool _running = false;

  bool get isRunning => _running;

  Future<AdminMutationResult> run({
    required Future<void> Function() save,
    required Future<void> Function() refresh,
    void Function(AdminMutationStatus status)? onStatus,
  }) async {
    if (_running) {
      return const AdminMutationResult._(AdminMutationStatus.alreadyRunning);
    }
    _running = true;
    try {
      onStatus?.call(AdminMutationStatus.saving);
      try {
        await save();
      } catch (error) {
        onStatus?.call(AdminMutationStatus.saveFailed);
        return AdminMutationResult._(
          AdminMutationStatus.saveFailed,
          error: error,
        );
      }

      onStatus?.call(AdminMutationStatus.refreshingAfterSave);
      try {
        await refresh();
        onStatus?.call(AdminMutationStatus.savedAndRefreshed);
        return const AdminMutationResult._(
          AdminMutationStatus.savedAndRefreshed,
        );
      } catch (error) {
        onStatus?.call(AdminMutationStatus.savedRefreshFailed);
        return AdminMutationResult._(
          AdminMutationStatus.savedRefreshFailed,
          error: error,
        );
      }
    } finally {
      _running = false;
    }
  }
}
