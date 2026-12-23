import 'package:material_ui/material_ui.dart';

import '../../../core/theme/admin_theme.dart';

import 'package:provider/provider.dart';

import '../../../app/layout/admin_page_header.dart';
import '../../../app/layout/admin_list_workspace.dart';
import '../../../app/layout/admin_form_layout.dart';
import '../../../app/layout/admin_data_table.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../data/categories_remote_data_source.dart';
import '../data/categories_repository.dart';
import '../models/category.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});
  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  String? _status;
  String? _active;
  final _searchController = TextEditingController();
  int _page = 1;
  late CategoriesRepository _repository;
  late Future<_CategoryView> _categories;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repository = CategoriesRepository(
      CategoriesRemoteDataSource(context.read<ApiClient>()),
    );
    _categories = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<_CategoryView> _load() async {
    final results = await Future.wait([
      _repository.list(
        CategoryFilters(
          status: _status,
          active: _active == null ? null : _active == 'true',
          search: _searchController.text.trim().isEmpty
              ? null
              : _searchController.text.trim(),
          page: _page,
        ),
      ),
      _repository.list(const CategoryFilters(status: 'APPROVED', limit: 100)),
    ]);
    return _CategoryView(results[0], results[1].items);
  }

  Future<void> _refresh() async {
    final loading = _load();
    setState(() {
      _categories = loading;
    });
    await loading;
  }

  Future<void> _editDialog([AdminCategory? category]) async {
    final value = await showDialog<_CategoryFormValue>(
      context: context,
      builder: (_) => _CategoryFormDialog(category: category),
    );
    if (value == null || !mounted) return;
    try {
      final csrf = context.read<AdminSession>().csrfToken;
      if (category == null) {
        await _repository.create(
          name: value.name,
          iconUrl: value.iconUrl,
          csrfToken: csrf,
        );
      } else {
        await _repository.edit(
          category.id,
          name: value.name,
          iconUrl: value.iconUrl,
          csrfToken: csrf,
        );
      }
      if (!mounted) return;
      try {
        await _refresh();
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              category == null
                  ? 'La categoría se guardó, pero no se pudo actualizar la lista.'
                  : 'La categoría se actualizó, pero no se pudo actualizar la lista.',
            ),
          ),
        );
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AdminTheme.brand,
          content: Text(
            category == null
                ? 'Categoría creada en estado pendiente.'
                : 'Categoría actualizada.',
          ),
        ),
      );
    } on ApiFailure catch (error) {
      if (error.isUnauthorized && mounted) {
        context.read<AdminSession>().expire();
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _changeActive(AdminCategory category, bool active) async {
    final action = active ? 'activar' : 'desactivar';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${action[0].toUpperCase()}${action.substring(1)} categoría',
        ),
        content: Text('¿Confirmás $action «${category.name}»?'),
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
    try {
      await _repository.setStatus(
        category.id,
        isActive: active,
        csrfToken: context.read<AdminSession>().csrfToken,
      );
      if (!mounted) return;
      try {
        await _refresh();
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'El cambio se guardó, pero no se pudo actualizar la lista.',
            ),
          ),
        );
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AdminTheme.brand,
          content: Text(
            'Estado actualizado.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } on ApiFailure catch (error) {
      if (error.isUnauthorized && mounted) {
        context.read<AdminSession>().expire();
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _moderate(AdminCategory category, String status) async {
    final label = status == 'APPROVED' ? 'aprobar' : 'rechazar';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar $label'),
        content: Text(
          '¿Querés $label «${category.name}»? Revisá los perfiles asociados antes de rechazarla.',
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
    try {
      await CategoriesRemoteDataSource(context.read<ApiClient>())
          .moderate(category.id, status);
      if (!mounted) return;
      try {
        await _refresh();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Cambio guardado. No se pudo actualizar el catálogo.',
              ),
            ),
          );
        }
      }
    } on ApiFailure catch (error) {
      if (!mounted) return;
      if (error.isUnauthorized) context.read<AdminSession>().expire();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _unifyCategory(
    AdminCategory source,
    List<AdminCategory> approved,
  ) async {
    String? targetId;
    final selectedTarget = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Unificar «${source.name}»'),
          content: SizedBox(
            width: 420,
            child: DropdownButtonFormField<String>(
              key: ValueKey(targetId),
              initialValue: targetId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Categoría aprobada de destino',
              ),
              items: [
                for (final category in approved)
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
              ],
              onChanged: (value) => setDialogState(() => targetId = value),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: targetId == null
                  ? null
                  : () => Navigator.pop(context, targetId),
              child: const Text('Continuar'),
            ),
          ],
        ),
      ),
    );
    if (selectedTarget == null || !mounted) return;

    final destination = approved.firstWhere(
      (category) => category.id == selectedTarget,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar unificación'),
        content: Text(
          'Se reasignarán las referencias de «${source.name}» a «${destination.name}». La categoría de origen dejará de estar disponible. ¿Continuar?',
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

    try {
      final result = await _repository.unify(
        source.id,
        selectedTarget,
        csrfToken: context.read<AdminSession>().csrfToken,
      );
      if (!mounted) return;
      try {
        await _refresh();
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'La unificación se guardó, pero no se pudo actualizar el catálogo.',
            ),
          ),
        );
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unificación confirmada. ${result['updatedProvidersCount'] ?? 0} prestadores afectados.',
          ),
        ),
      );
    } on ApiFailure catch (error) {
      if (error.isUnauthorized && mounted) {
        context.read<AdminSession>().expire();
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => AdminListPage(
    title: 'Catálogo de categorías',
    onRefresh: _refresh,
    search: TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: 'Buscar categoría',
        hintText: 'Nombre de la categoría',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpiar búsqueda',
                onPressed: () {
                  _searchController.clear();
                  _page = 1;
                  _refresh();
                },
                icon: const Icon(Icons.close),
              ),
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) {
        _page = 1;
        _refresh();
      },
    ),
    filters: Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        AdminFilterSelect<String>(
          value: _status,
          hint: const Text('Estado'),
          items: const [
            DropdownMenuItem(value: null, child: Text('Estado')),
            DropdownMenuItem(value: 'PENDING', child: Text('Pendiente')),
            DropdownMenuItem(value: 'APPROVED', child: Text('Aprobada')),
            DropdownMenuItem(value: 'REJECTED', child: Text('Rechazada')),
          ],
          onChanged: (value) => setState(() {
            _status = value;
            _page = 1;
            _categories = _load();
          }),
        ),
        AdminFilterSelect<String>(
          value: _active,
          hint: const Text('Toda actividad'),
          items: const [
            DropdownMenuItem(value: null, child: Text('Toda actividad')),
            DropdownMenuItem(value: 'true', child: Text('Activas')),
            DropdownMenuItem(value: 'false', child: Text('Inactivas')),
          ],
          onChanged: (value) => setState(() {
            _active = value;
            _page = 1;
            _categories = _load();
          }),
        ),
        if (_status != null ||
            _active != null ||
            _searchController.text.isNotEmpty)
          TextButton.icon(
            onPressed: () {
              _status = null;
              _active = null;
              _searchController.clear();
              _page = 1;
              _refresh();
            },
            icon: const Icon(Icons.filter_alt_off_outlined),
            label: const Text('Limpiar filtros'),
          ),
      ],
    ),
    children: [
      AdminPageHeader(
        section: 'Gestión',
        title: 'Categorías',
        description: 'Organiza y revisa el catálogo de categorías.',
        icon: Icons.category_outlined,
        trailing: AdminCreateButton(
          label: 'Nueva categoría',
          onPressed: () => _editDialog(),
        ),
      ),
      const SizedBox(height: 24),
      FutureBuilder<_CategoryView>(
        future: _categories,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasError) {
            if (snapshot.error is ApiFailure &&
                (snapshot.error! as ApiFailure).isUnauthorized) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => context.read<AdminSession>().expire(),
              );
            }
            return _CategoryMessage(
              message: snapshot.error is ApiFailure
                  ? (snapshot.error! as ApiFailure).message
                  : 'No se pudieron cargar las categorías.',
              onRetry: _refresh,
            );
          }
          final view = snapshot.data;
          final categoryPage = view?.page;
          final categories = categoryPage?.items ?? const <AdminCategory>[];
          if (categories.isEmpty) {
            return const _CategoryMessage(
              message: 'No hay categorías que coincidan con estos filtros.',
            );
          }
          final approved = view?.approved ?? const <AdminCategory>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminDataTable(
                columns: const [
                  DataColumn(label: Text('Categoría')),
                  DataColumn(label: Text('Estado')),
                  DataColumn(label: Text('Actividad')),
                  DataColumn(label: Text('Prestadores')),
                  DataColumn(label: Text('Acciones')),
                ],
                rows: [
                  for (final category in categories)
                    DataRow(
                      cells: [
                        DataCell(Text(category.name)),
                        DataCell(AdminStatusBadge(label: category.status)),
                        DataCell(
                          AdminStatusBadge(
                            label: category.isActive ? 'Activa' : 'Inactiva',
                            positive: category.isActive,
                          ),
                        ),
                        DataCell(
                          Text(
                            '${category.primaryCount} principales · ${category.secondaryCount} secundarias',
                          ),
                        ),
                        DataCell(
                          PopupMenuButton<String>(
                            tooltip: 'Acciones de categoría',
                            onSelected: (action) {
                              if (action == 'edit') {
                                _editDialog(category);
                              }
                              if (action == 'active') {
                                _changeActive(category, !category.isActive);
                              }
                              if (action == 'approve')
                                _moderate(category, 'APPROVED');
                              if (action == 'reject')
                                _moderate(category, 'REJECTED');
                              if (action == 'unify') {
                                _unifyCategory(category, approved);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Editar'),
                              ),
                              PopupMenuItem(
                                value: 'active',
                                child: Text(
                                  category.isActive ? 'Desactivar' : 'Activar',
                                ),
                              ),
                              if (category.status == 'PENDING') ...[
                                const PopupMenuItem(
                                  value: 'approve',
                                  child: Text('Aprobar'),
                                ),
                                const PopupMenuItem(
                                  value: 'reject',
                                  child: Text('Rechazar'),
                                ),
                              ],
                              if (category.status == 'PENDING' &&
                                  approved.isNotEmpty)
                                const PopupMenuItem(
                                  value: 'unify',
                                  child: Text('Unificar con otra categoría'),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Página anterior',
                    onPressed: _page <= 1
                        ? null
                        : () => setState(() {
                            _page--;
                            _categories = _load();
                          }),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('Página $_page'),
                  IconButton(
                    tooltip: 'Página siguiente',
                    onPressed: _page >= (categoryPage?.totalPages ?? 0)
                        ? null
                        : () => setState(() {
                            _page++;
                            _categories = _load();
                          }),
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
}

class _CategoryMessage extends StatelessWidget {
  const _CategoryMessage({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      children: [
        Text(message),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}

class _CategoryView {
  const _CategoryView(this.page, this.approved);
  final CategoryPage page;
  final List<AdminCategory> approved;
}

class _CategoryFormValue {
  const _CategoryFormValue(this.name, this.iconUrl);
  final String name;
  final String? iconUrl;
}

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({this.category});
  final AdminCategory? category;
  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _icon;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.category?.name ?? '');
    _icon = TextEditingController(text: widget.category?.iconUrl ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _icon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(
      widget.category == null ? 'Nueva categoría' : 'Editar categoría',
    ),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: AdminFormLayout(
          groups: [
            [
              TextFormField(
                controller: _name,
                autofocus: true,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) => value == null || value.trim().length < 2
                    ? 'Ingresá al menos 2 caracteres'
                    : null,
              ),
              TextFormField(
                controller: _icon,
                decoration: const InputDecoration(
                  labelText: 'URL del ícono (opcional)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  return Uri.tryParse(value)?.hasAbsolutePath == true
                      ? null
                      : 'Ingresá una URL válida';
                },
              ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(
            context,
            _CategoryFormValue(
              _name.text.trim(),
              _icon.text.trim().isEmpty ? null : _icon.text.trim(),
            ),
          );
        },
        child: const Text('Guardar'),
      ),
    ],
  );
}
