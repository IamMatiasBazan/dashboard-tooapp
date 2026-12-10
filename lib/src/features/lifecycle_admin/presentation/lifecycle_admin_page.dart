import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/layout/admin_data_table.dart';
import '../../../app/layout/admin_form_layout.dart';
import '../../../core/theme/admin_theme.dart';
import '../../../app/layout/admin_page_header.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../data/lifecycle_admin_repository.dart';
import '../models/lifecycle_admin.dart';
import 'lifecycle_admin_controller.dart';

class LifecycleAdminPage extends StatefulWidget {
  const LifecycleAdminPage({super.key});
  @override
  State<LifecycleAdminPage> createState() => _LifecycleAdminPageState();
}

class _LifecycleAdminPageState extends State<LifecycleAdminPage> {
  late final LifecycleAdminController _state;
  final _days = TextEditingController(),
      _settingsReason = TextEditingController();
  final _settingsForm = GlobalKey<FormState>();
  bool _initialized = false,
      _dirty = false;
  @override
  void initState() {
    super.initState();
    _state = LifecycleAdminController(
      LifecycleAdminRepository(context.read<ApiClient>()),
    );
    _state.addListener(_updated);
    _state.load();
  }

  void _updated() {
    if (!mounted) return;
    if (_state.unauthorized) {
      context.read<AdminSession>().expire();
      return;
    }
    if (_state.settings != null && !_initialized) {
      _applySettings();
    }
    setState(() {});
  }

  void _applySettings() {
    final value = _state.settings!;
    _days.text = value.trialDays.toString();
    _initialized = true;
    _dirty = false;
  }

  @override
  void dispose() {
    _state.removeListener(_updated);
    _state.dispose();
    for (final controller in [_days, _settingsReason]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<bool> _confirm(String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar cambio'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _save() async {
    if (!_settingsForm.currentState!.validate()) return;
    if (!await _confirm('Se actualizará la duración para los nuevos trials. Los trials actuales no cambiarán.')) {
      return;
    }
    if (!mounted) return;
    final value = LifecycleSettings(
      trialDays: int.parse(_days.text),
    );
    if (await _state.save(value, _settingsReason.text.trim()) && mounted) {
      setState(() {
        _applySettings();
        _settingsReason.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 16 : 32),
    children: [
      const AdminPageHeader(
        section: 'Gestión',
        title: 'Trials y pagos',
        description: 'Duración general para nuevos trials y pagos registrados.',
        icon: Icons.tune_outlined,
      ),
      if (_state.operationError != null || _state.message != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            _state.operationError ?? _state.message!,
            style: TextStyle(
              color: _state.operationError != null
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
          ),
        ),
      if (_state.loadingSettings) const LinearProgressIndicator(),
      if (_state.settingsError != null)
        _failure(_state.settingsError!, _state.loadSettings),
      if (_initialized)
        _panel(
          'Reglas globales',
          Form(
            key: _settingsForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _days,
                  enabled: !_state.saving,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duración del trial (días)',
                  ),
                  onChanged: (_) => _dirty = true,
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return n == null || n < 1 || n > 3650
                        ? 'Ingresá entre 1 y 3650 días.'
                        : null;
                  },
                ),
                TextFormField(
                  controller: _settingsReason,
                  enabled: !_state.saving,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Motivo del cambio',
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Ingresá un motivo.'
                      : null,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton(
                      onPressed: _state.saving ? null : _save,
                      child: const Text('Guardar configuración'),
                    ),
                    TextButton(
                      onPressed: _state.saving
                          ? null
                          : () async {
                              if (_dirty &&
                                  !await _confirm(
                                    'Se descartarán los cambios locales para volver a leer la configuración.',
                                  )) {
                                return;
                              }
                              if (!mounted) return;
                              _initialized = false;
                              await _state.loadSettings();
                            },
                      child: const Text('Recargar configuración'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      _panel(
        'Pagos y checkouts',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_state.loadingPayments) const LinearProgressIndicator(),
            if (_state.paymentsError != null)
              _failure(_state.paymentsError!, () => _state.loadPayments()),
            if (!_state.loadingPayments &&
                _state.paymentsError == null &&
                _state.payments != null) ...[
              if (_state.payments!.items.isEmpty)
                const Text('Todavía no hay pagos registrados.')
              else
                AdminDataTable(
                  columns: const [
                    DataColumn(label: Text('Checkout')),
                    DataColumn(label: Text('Prestador')),
                    DataColumn(label: Text('Estado')),
                    DataColumn(label: Text('Importe')),
                    DataColumn(label: Text('Pago externo')),
                    DataColumn(label: Text('Seguimiento')),
                  ],
                  rows: _state.payments!.items
                      .map(
                        (p) => DataRow(
                          cells: [
                            DataCell(SelectableText(p.id)),
                            DataCell(SelectableText(p.providerId)),
                            DataCell(Text(p.status)),
                            DataCell(Text(p.formattedAmount)),
                            DataCell(Text(p.externalId ?? '—')),
                            DataCell(
                              Text(p.requiresReview ? 'Revisar' : 'Sin alerta'),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Página ${_state.page} · ${_state.payments!.total} registros',
                  ),
                  IconButton(
                    tooltip: 'Página anterior',
                    onPressed: _state.page > 1
                        ? () => _state.loadPayments(
                            requestedPage: _state.page - 1,
                          )
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Página siguiente',
                    onPressed: _state.page * 20 < _state.payments!.total
                        ? () => _state.loadPayments(
                            requestedPage: _state.page + 1,
                          )
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                  IconButton(
                    tooltip: 'Actualizar pagos',
                    onPressed: () => _state.loadPayments(),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ],
  );
  Widget _failure(String message, VoidCallback retry) => Column(
    children: [
      Text(message),
      TextButton(onPressed: retry, child: const Text('Reintentar')),
    ],
  );
  Widget _panel(String title, Widget child) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AdminTheme.formGroupSpacing),
      child: AdminFormLayout(
        groups: [
          [Text(title, style: Theme.of(context).textTheme.titleLarge)],
          [child],
        ],
      ),
    ),
  );
}
