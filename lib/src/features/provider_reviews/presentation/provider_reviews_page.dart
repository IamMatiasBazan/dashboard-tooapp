import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';
import 'package:web/web.dart' as web;

import '../../../app/layout/admin_data_table.dart';
import '../../../app/layout/admin_page_header.dart';
import '../../../app/layout/admin_list_workspace.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../data/provider_reviews_repository.dart';
import '../models/provider_review.dart';
import '../../../core/utils/command_id.dart';

class ProviderReviewsPage extends StatefulWidget {
  const ProviderReviewsPage({super.key});
  @override
  State<ProviderReviewsPage> createState() => _ProviderReviewsPageState();
}

class _ProviderReviewsPageState extends State<ProviderReviewsPage> {
  late final ProviderReviewsRepository _repository;
  late Future<ProviderReviewPage> _reviews;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _repository = ProviderReviewsRepository(context.read<ApiClient>());
    _reviews = _repository.list();
  }

  Future<void> _refresh() async {
    final loading = _repository.list(page: _page);
    setState(() {
      _reviews = loading;
    });
    await loading;
  }

  void _showSavedRefreshError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'La decisión se guardó, pero no se pudo actualizar la lista.',
        ),
      ),
    );
  }

  void _showError(Object error) {
    if (!mounted) return;
    if (error is ApiFailure && error.isUnauthorized) {
      context.read<AdminSession>().expire();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error is ApiFailure
              ? error.message
              : 'No se pudo completar la operación.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AdminListPage(
    title: 'Solicitudes de revisión',
    onRefresh: _refresh,
    children: [
      AdminPageHeader(
        section: 'Personas',
        title: 'Revisión de prestadores',
        description: 'Verificá identidad y perfil antes de habilitar el primer período de prueba.',
        icon: Icons.fact_check_outlined,
      ),
      const SizedBox(height: 24),
      FutureBuilder<ProviderReviewPage>(
        future: _reviews,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ErrorCard(
              message: snapshot.error.toString(),
              onRetry: _refresh,
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(48),
                child: CircularProgressIndicator(),
              ),
            );
          }
          final page = snapshot.data!;
          if (page.items.isEmpty) return _EmptyCard(total: page.total);
          return Column(
            children: [
              AdminDataTable(
                columns: const [
                  DataColumn(label: Text('Prestador')),
                  DataColumn(label: Text('Categoría')),
                  DataColumn(label: Text('Enviado')),
                  DataColumn(label: Text('Estado')),
                  DataColumn(label: Text('')),
                ],
                rows: page.items
                    .map(
                      (item) => DataRow(
                        cells: [
                          DataCell(
                            Text(item.name.isEmpty ? 'Sin nombre' : item.name),
                          ),
                          DataCell(Text(item.category)),
                          DataCell(Text(_date(item.submittedAt))),
                          const DataCell(AdminStatusBadge(label: 'Pendiente')),
                          DataCell(
                            FilledButton(
                              onPressed: () => _open(item),
                              child: const Text('Revisar'),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(growable: false),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('Página $_page · ${page.total} solicitudes'),
                  IconButton(
                    onPressed: _page > 1
                        ? () => setState(() {
                            _page--;
                            _reviews = _repository.list(page: _page);
                          })
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    onPressed: _page * 100 < page.total
                        ? () => setState(() {
                            _page++;
                            _reviews = _repository.list(page: _page);
                          })
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    ],
  );

  Future<void> _open(ProviderReviewItem item) async {
    try {
      final detail = await _repository.detail(item.id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _ProviderReviewDialog(
          item: item,
          detail: detail,
          repository: _repository,
          onError: _showError,
          onDecided: _refresh,
          onRefreshFailed: _showSavedRefreshError,
        ),
      );
    } catch (error) {
      if (mounted) _showError(error);
    }
  }
}

class _ProviderReviewDialog extends StatefulWidget {
  const _ProviderReviewDialog({
    required this.item,
    required this.detail,
    required this.repository,
    required this.onError,
    required this.onDecided,
    required this.onRefreshFailed,
  });
  final ProviderReviewItem item;
  final ProviderReviewDetail detail;
  final ProviderReviewsRepository repository;
  final void Function(Object) onError;
  final Future<void> Function() onDecided;
  final VoidCallback onRefreshFailed;
  @override
  State<_ProviderReviewDialog> createState() => _ProviderReviewDialogState();
}

class _ProviderReviewDialogState extends State<_ProviderReviewDialog> {
  final _reason = TextEditingController();
  bool _busy = false;
  bool _avatarRefreshAttempted = false;
  late ProviderReviewDetail _detail;
  String? _licenseUrl;
  String? _commandId;
  String? _commandPayload;

  @override
  void initState() {
    super.initState();
    _detail = widget.detail;
  }

  List<ReviewHistoryEntry> get _history => _detail.history;
  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final identity = _detail.identity;
    final profile = _detail.profile;
    final avatarUrl = _detail.avatarUrl;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text('Revisión: ${widget.item.name}'),
        content: SizedBox(
          width: 620,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (avatarUrl != null)
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        avatarUrl,
                        key: ValueKey(avatarUrl),
                        height: 220,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _avatarRefreshAttempted
                            ? const Text(
                                'No se pudo cargar la selfie temporal.',
                              )
                            : TextButton.icon(
                                onPressed: _refreshAvatar,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Actualizar selfie temporal'),
                              ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                _section('Identidad'),
                _line(
                  'Nombre',
                  '${identity.firstName ?? ''} ${identity.lastName ?? ''}'
                      .trim(),
                ),
                _line('DNI', identity.dni),
                _line('Email', identity.email),
                _line('Cuenta de usuario', widget.item.userId),
                _line('Teléfono', identity.phone),
                _line(
                  'Domicilio declarado',
                  '${identity.documentAddress ?? ''}, ${identity.documentLocality ?? ''}',
                ),
                _section('Perfil profesional'),
                _line(
                  'Categoría principal',
                  _detail.primaryCategoryName ?? widget.item.category,
                ),
                if (_detail.primaryCategoryStatus == 'PENDING')
                  _line('Estado de categoría', 'Pendiente de moderación'),
                _line('Descripción', profile.bio),
                _line(
                  'Experiencia',
                  profile.experienceYears == null
                      ? null
                      : '${profile.experienceYears} años',
                ),
                _line('Matrícula', profile.matriculaNumber),
                if (profile.isMatriculado) ...[
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _showLicense,
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Consultar documento de matrícula'),
                  ),
                  if (_licenseUrl != null)
                    TextButton(
                      onPressed: () => web.window.open(
                        _licenseUrl!,
                        '_blank',
                        'noopener,noreferrer',
                      ),
                      child: const Text('Abrir documento (enlace temporal)'),
                    ),
                ],
                if (_detail.missingFields.isNotEmpty)
                  _line(
                    'Requisitos incompletos',
                    _detail.missingFields.join(', '),
                  ),
                if (_history.isNotEmpty) ...[
                  _section('Historial de revisión'),
                  for (final entry in _history)
                    _line(
                      '${entry.action} · ${_date(entry.createdAt)}',
                      entry.reason,
                    ),
                ],
                _section('Solicitar correcciones'),
                TextField(
                  controller: _reason,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Motivo claro para el prestador',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          OutlinedButton(
            onPressed: _busy ? null : () => _decide(false),
            child: const Text('Pedir correcciones'),
          ),
          FilledButton(
            onPressed: _busy || _detail.missingFields.isNotEmpty
                ? null
                : () => _decide(true),
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Aprobar y activar trial'),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshAvatar() async {
    setState(() {
      _busy = true;
      _avatarRefreshAttempted = true;
    });
    try {
      final refreshed = await widget.repository.detail(widget.item.id);
      if (!mounted) return;
      setState(() => _detail = refreshed);
    } catch (error) {
      if (mounted) widget.onError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showLicense() async {
    setState(() => _busy = true);
    try {
      final url = await widget.repository.licenseUrl(widget.item.id);
      if (!mounted) return;
      if (url == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay documento de matrícula cargado.'),
          ),
        );
      } else {
        setState(() => _licenseUrl = url);
      }
    } catch (error) {
      if (mounted) widget.onError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decide(bool approve) async {
    final submittedAt = _detail.submittedAt;
    if (submittedAt == null || (!approve && _reason.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'El motivo es obligatorio para solicitar correcciones.',
          ),
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final payload =
          '$approve|submitted:$submittedAt|reason:${_reason.text.trim()}';
      if (_commandPayload != payload) {
        _commandPayload = payload;
        _commandId = newCommandId();
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(approve ? 'Aprobar prestador' : 'Solicitar correcciones'),
          content: Text(
            approve
                ? 'La aprobación iniciará el trial del prestador.'
                : 'Se enviará el motivo indicado al prestador.',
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
      if (!mounted) return;
      if (confirmed != true) {
        setState(() => _busy = false);
        return;
      }
      await widget.repository.decide(
        id: widget.item.id,
        submittedAt: submittedAt,
        approve: approve,
        reason: _reason.text.trim(),
        commandId: _commandId!,
      );
      if (!mounted) return;
      try {
        await widget.onDecided();
      } catch (_) {
        if (!mounted) return;
        Navigator.pop(context);
        widget.onRefreshFailed();
        return;
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        widget.onError(error);
        if (error is ApiFailure && error.isConflict) {
          try {
            await widget.onDecided();
          } catch (_) {}
          if (mounted) {
            Navigator.pop(context);
          }
        }
      }
    }
  }
}

Widget _section(String title) => Padding(
  padding: const EdgeInsets.only(top: 18, bottom: 8),
  child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
);
Widget _line(String label, Object? value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 3),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 165,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      Expanded(
        child: Text(
          value?.toString().isNotEmpty == true ? value.toString() : '—',
        ),
      ),
    ],
  ),
);
String _date(DateTime? value) => value == null
    ? '—'
    : '${value.toLocal().day.toString().padLeft(2, '0')}/${value.toLocal().month.toString().padLeft(2, '0')}/${value.toLocal().year}';

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.total});
  final int total;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Icon(Icons.check_circle_outline, size: 42),
          const SizedBox(height: 12),
          Text(
            total == 0
                ? 'No hay solicitudes pendientes.'
                : 'No hay solicitudes pendientes en esta página.',
          ),
        ],
      ),
    ),
  );
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text('No se pudo cargar la cola. $message'),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}
