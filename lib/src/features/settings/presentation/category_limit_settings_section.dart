import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/layout/admin_form_layout.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/theme/admin_theme.dart';
import '../../../core/utils/command_id.dart';
import '../../lifecycle_admin/data/lifecycle_admin_repository.dart';

class CategoryLimitSettingsSection extends StatefulWidget {
  const CategoryLimitSettingsSection({super.key});

  @override
  State<CategoryLimitSettingsSection> createState() => _CategoryLimitSettingsSectionState();
}

class _CategoryLimitSettingsSectionState extends State<CategoryLimitSettingsSection> {
  final _limit = TextEditingController();
  final _reason = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final LifecycleAdminRepository _repository;
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  bool _refreshPending = false;
  String? _commandPayload;
  String? _commandId;
  String? _error;
  String? _message;

  @override
  void initState() {
    super.initState();
    _repository = LifecycleAdminRepository(context.read<ApiClient>());
    _load();
  }

  @override
  void dispose() {
    _limit.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final settings = await _repository.settings();
      if (!mounted) return;
      if (settings.maxSecondaryCategories == null) throw const FormatException('Configuración incompleta');
      _limit.text = settings.maxSecondaryCategories.toString();
      _dirty = false;
      _refreshPending = false;
      setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      if (error is ApiFailure && error.isUnauthorized) {
        context.read<AdminSession>().expire();
      }
      setState(() {
        _loading = false;
        _error = error is ApiFailure
            ? error.message
            : 'No se pudo actualizar la configuración.';
      });
    }
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar cambio'),
        content: const Text(
          'Se actualizará el máximo permitido de categorías secundarias. Las selecciones existentes se conservarán.',
        ),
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
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _saving = true;
      _error = null;
      _message = null;
    });
    final days = int.parse(_limit.text);
    final reason = _reason.text.trim();
    final payload = '$days|$reason';
    if (_commandPayload != payload) {
      _commandPayload = payload;
      _commandId = newCommandId();
    }
    try {
      await _repository.saveCategoryLimit(
        days,
        _commandId!,
        reason,
      );
      _commandPayload = null;
      _commandId = null;
    } catch (error) {
      if (!mounted) return;
      if (error is ApiFailure && error.isUnauthorized) {
        context.read<AdminSession>().expire();
      }
      setState(() {
        _saving = false;
        _error = error is ApiFailure
            ? error.message
            : 'No se pudo guardar la configuración.';
      });
      return;
    }

    try {
      final persisted = await _repository.settings();
      if (!mounted) return;
      setState(() {
        if (persisted.maxSecondaryCategories == null) throw const FormatException('Configuración incompleta');
        _limit.text = persisted.maxSecondaryCategories.toString();
        _reason.clear();
        _dirty = false;
        _refreshPending = false;
        _message = 'Configuración guardada y verificada.';
        _saving = false;
      });
    } catch (error) {
      if (!mounted) return;
      if (error is ApiFailure && error.isUnauthorized) {
        context.read<AdminSession>().expire();
      }
      setState(() {
        _saving = false;
        _dirty = false;
        _refreshPending = true;
        _error = error is ApiFailure
            ? 'El cambio se guardó, pero no se pudo actualizar la pantalla. ${error.message}'
            : 'El cambio se guardó, pero no se pudo actualizar la pantalla.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AdminTheme.space24),
    child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(color: AdminTheme.border),
          const SizedBox(height: AdminTheme.space20),
          Text('Categorías secundarias', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AdminTheme.space8),
          Text(
            'Definí cuántos servicios adicionales puede seleccionar cada prestador.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AdminTheme.textMuted),
          ),
          const SizedBox(height: AdminTheme.space20),
          if (_loading)
            const LinearProgressIndicator()
          else if (_error != null && _limit.text.isEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                TextButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Reintentar')),
              ],
            )
          else
            Form(
              key: _formKey,
              child: AdminFormLayout(
                groups: [
                  [
                  TextFormField(
                    controller: _limit,
                    enabled: !_saving,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Máximo de categorías secundarias'),
                    onChanged: (_) => setState(() => _dirty = true),
                    validator: (value) {
                      final days = int.tryParse(value ?? '');
                      return days == null || days < 0 || days > 100
                          ? 'Ingresá un número entre 0 y 100.'
                          : null;
                    },
                  ),
                  TextFormField(
                    controller: _reason,
                    enabled: !_saving,
                    maxLength: 1000,
                    decoration: const InputDecoration(labelText: 'Motivo del cambio'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Ingresá un motivo.'
                        : null,
                  ),
                  Wrap(
                    spacing: AdminTheme.space12,
                    runSpacing: AdminTheme.space12,
                    children: [
                      FilledButton(
                        onPressed: _saving || !_dirty || _refreshPending
                            ? null
                            : _save,
                        child: Text(_saving ? 'Guardando…' : 'Guardar configuración'),
                      ),
                      TextButton.icon(
                        onPressed: _saving ? null : _load,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Recargar'),
                      ),
                    ],
                  ),
                  ],
                ],
              ),
            ),
          if (_message != null) ...[
            const SizedBox(height: AdminTheme.space12),
            Text(_message!, style: const TextStyle(color: AdminTheme.success)),
          ],
          if (_error != null && _limit.text.isNotEmpty) ...[
            const SizedBox(height: AdminTheme.space12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            TextButton.icon(onPressed: _saving ? null : _load, icon: const Icon(Icons.refresh), label: const Text('Reintentar lectura')),
          ],
        ],
      ),
  );
}
