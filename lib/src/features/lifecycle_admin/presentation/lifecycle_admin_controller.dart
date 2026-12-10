import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/command_id.dart';
import '../data/lifecycle_admin_repository.dart';
import '../models/lifecycle_admin.dart';

class LifecycleAdminController extends ChangeNotifier {
  LifecycleAdminController(this.repository);
  final LifecycleAdminRepository repository;
  LifecycleSettings? settings;
  LifecyclePaymentPage? payments;
  String? settingsError, paymentsError, operationError, message;
  bool loadingSettings = false,
      loadingPayments = false,
      saving = false,
      unauthorized = false;
  bool _disposed = false;
  int page = 1;
  String? _command, _commandPayload;
  void _emit() {
    if (!_disposed) notifyListeners();
  }

  String _error(Object e) {
    if (e is ApiFailure) {
      if (e.isUnauthorized) unauthorized = true;
      return e.message;
    }
    return 'No se pudo completar la operación.';
  }

  Future<void> load() async {
    await Future.wait([loadSettings(), loadPayments()]);
  }

  Future<void> loadSettings() async {
    loadingSettings = true;
    settingsError = null;
    _emit();
    try {
      settings = await repository.settings();
    } catch (e) {
      settingsError = _error(e);
    } finally {
      loadingSettings = false;
      _emit();
    }
  }

  Future<void> loadPayments({int? requestedPage}) async {
    if (loadingPayments) return;
    page = requestedPage ?? page;
    loadingPayments = true;
    paymentsError = null;
    _emit();
    try {
      payments = await repository.payments(page);
    } catch (e) {
      paymentsError = _error(e);
    } finally {
      loadingPayments = false;
      _emit();
    }
  }

  String _id(Object payload) {
    final encoded = jsonEncode(payload);
    if (_commandPayload != encoded) {
      _commandPayload = encoded;
      _command = newCommandId();
    }
    return _command!;
  }

  Future<bool> save(LifecycleSettings value, String reason) async {
    return _run(() async {
      settings = await repository.saveSettings(
        value,
        _id(value.command('', reason)),
        reason,
      );
      message = 'Configuración guardada.';
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (saving) return false;
    saving = true;
    operationError = null;
    message = null;
    _emit();
    try {
      await action();
      _command = null;
      _commandPayload = null;
      return true;
    } catch (e) {
      operationError = _error(e);
      return false;
    } finally {
      saving = false;
      _emit();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
