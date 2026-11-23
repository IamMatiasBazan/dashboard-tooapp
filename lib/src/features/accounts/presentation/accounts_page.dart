import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/layout/admin_data_table.dart';
import '../../../app/layout/admin_filter_panel.dart';
import '../../../app/layout/admin_form_layout.dart';
import '../../../app/layout/admin_page_header.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../data/admin_accounts_remote_data_source.dart';
import '../data/admin_accounts_repository.dart';
import '../models/admin_account.dart';
import '../../users/data/users_remote_data_source.dart';
import '../../users/data/users_repository.dart';
import '../../users/models/admin_user.dart';
import '../../providers/data/providers_remote_data_source.dart';
import '../../providers/data/providers_repository.dart';
import '../../providers/models/admin_provider.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key, this.initialAccountType});

  final String? initialAccountType;
  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  final _search = TextEditingController();
  String? _type;
  String? _active;
  String? _localityId;
  String? _categoryId;
  String? _available;
  int _page = 1;
  late final AdminAccountsRepository _repository;
  late final UsersRepository _usersRepository;
  late final ProvidersRepository _providersRepository;
  late Future<AdminAccountPage> _accounts;
  late Future<List<AdminAccountLocality>> _localities;
  late Future<List<AdminAccountCategory>> _categories;

  @override
  void initState() {
    super.initState();
    _type = widget.initialAccountType == 'PROVIDER'
        ? 'PROVIDER'
        : widget.initialAccountType == 'CLIENT'
        ? 'CLIENT'
        : null;
    _repository = AdminAccountsRepository(
      AdminAccountsRemoteDataSource(context.read<ApiClient>()),
    );
    final api = context.read<ApiClient>();
    _usersRepository = UsersRepository(UsersRemoteDataSource(api));
    _providersRepository = ProvidersRepository(ProvidersRemoteDataSource(api));
    _accounts = _load();
    _localities = _repository.localities();
    _categories = _repository.categories();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<AdminAccountPage> _load() => _repository.list(
    AdminAccountFilters(
      search: _search.text,
      type: switch (_type) {
        'CLIENT' => AdminAccountType.client,
        'PROVIDER' => AdminAccountType.provider,
        _ => null,
      },
      isAccountActive: _active == null ? null : _active == 'true',
      localityId: _localityId,
      categoryId: _type == 'CLIENT' ? null : _categoryId,
      isAvailable: _type == 'CLIENT' || _available == null
          ? null
          : _available == 'true',
      page: _page,
    ),
  );

  void _refresh() {
    setState(() {
      _accounts = _load();
    });
  }

  void _filtersChanged() => setState(() {
    _page = 1;
    _accounts = _load();
  });

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 16 : 32),
    children: [
      const AdminPageHeader(
        section: 'Personas',
        title: 'Usuarios y prestadores',
        description: 'Consulta las cuentas registradas en TooApp desde una lista unificada.',
        icon: Icons.people_outline,
      ),
      const SizedBox(height: 24),
      AdminFilterPanel(
        title: 'Buscar y filtrar cuentas',
        description:
            'Los filtros se aplican a usuarios y prestadores en conjunto.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Nombre, correo o teléfono',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar búsqueda',
                        onPressed: () {
                          _search.clear();
                          _filtersChanged();
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _filtersChanged(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _dropdown(
                  'Todos los tipos',
                  _type,
                  const [('CLIENT', 'Usuarios'), ('PROVIDER', 'Prestadores')],
                  (value) {
                    _type = value;
                    if (value == 'CLIENT') {
                      _categoryId = null;
                      _available = null;
                    }
                    _filtersChanged();
                  },
                ),
                _dropdown(
                  'Todos los estados',
                  _active,
                  const [('true', 'Activos'), ('false', 'Desactivados')],
                  (value) {
                    _active = value;
                    _filtersChanged();
                  },
                ),
                FutureBuilder<List<AdminAccountLocality>>(
                  future: _localities,
                  builder: (context, snapshot) => _dropdown(
                    'Todas las localidades',
                    _localityId,
                    (snapshot.data ?? const [])
                        .map((item) => (item.id, item.name))
                        .toList(),
                    (value) {
                      _localityId = value;
                      _filtersChanged();
                    },
                  ),
                ),
                if (_type != 'CLIENT')
                  FutureBuilder<List<AdminAccountCategory>>(
                    future: _categories,
                    builder: (context, snapshot) => _dropdown(
                      'Todas las categorías',
                      _categoryId,
                      (snapshot.data ?? const [])
                          .map((item) => (item.id, item.name))
                          .toList(),
                      (value) {
                        _categoryId = value;
                        _filtersChanged();
                      },
                    ),
                  ),
                if (_type != 'CLIENT')
                  _dropdown(
                    'Toda disponibilidad',
                    _available,
                    const [
                      ('true', 'Disponibles'),
                      ('false', 'No disponibles'),
                    ],
                    (value) {
                      _available = value;
                      _filtersChanged();
                    },
                  ),
                IconButton.filledTonal(
                  tooltip: 'Actualizar cuentas',
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                ),
                if (_hasFilters)
                  TextButton.icon(
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: const Text('Limpiar filtros'),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Cuentas registradas',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      FutureBuilder<AdminAccountPage>(
        future: _accounts,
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
            return _Message(
              message: snapshot.error is ApiFailure
                  ? (snapshot.error! as ApiFailure).message
                  : 'No se pudieron cargar las cuentas.',
              onRetry: _refresh,
            );
          }
          final data = snapshot.data!;
          if (data.items.isEmpty) {
            return const _Message(
              message: 'No hay cuentas que coincidan con estos filtros.',
            );
          }
          return Column(
            children: [
              AdminDataTable(
                columns: const [
                  DataColumn(label: Text('Cuenta')),
                  DataColumn(label: Text('Correo')),
                  DataColumn(label: Text('Tipo')),
                  DataColumn(label: Text('Estado')),
                  DataColumn(label: Text('Localidad / rubro')),
                  DataColumn(label: Text('Disponibilidad')),
                  DataColumn(label: Text('Registro')),
                  DataColumn(label: Text('Acciones')),
                ],
                rows: [
                  for (final item in data.items)
                    DataRow(
                      cells: [
                        DataCell(Text(item.fullName)),
                        DataCell(Text(item.email ?? 'Sin correo')),
                        DataCell(
                          Text(
                            item.type == AdminAccountType.client
                                ? 'Cliente'
                                : 'Prestador',
                          ),
                        ),
                        DataCell(
                          AdminStatusBadge(
                            label: item.isAccountActive
                                ? 'Activa'
                                : 'Desactivada',
                            positive: item.isAccountActive,
                          ),
                        ),
                        DataCell(
                          Text(
                            item.type == AdminAccountType.provider
                                ? (item.primaryCategoryName ?? 'Sin rubro')
                                : (item.locality?.name ?? 'Sin localidad'),
                          ),
                        ),
                        DataCell(
                          Text(
                            item.type == AdminAccountType.provider
                                ? (item.isAvailable == true
                                      ? 'Disponible'
                                      : 'No disponible')
                                : '—',
                          ),
                        ),
                        DataCell(
                          Text(
                            item.createdAt == null
                                ? '—'
                                : MaterialLocalizations.of(
                                    context,
                                  ).formatShortDate(item.createdAt!.toLocal()),
                          ),
                        ),
                        DataCell(
                          PopupMenuButton<String>(
                            tooltip: item.type == AdminAccountType.client
                                ? 'Acciones de usuario'
                                : 'Acciones de prestador',
                            onSelected: (action) {
                              if (action == 'edit') _edit(item);
                              if (action == 'status') _toggleStatus(item);
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(
                                  item.type == AdminAccountType.client
                                      ? 'Editar usuario'
                                      : 'Editar ficha',
                                ),
                              ),
                              PopupMenuItem(
                                value: 'status',
                                child: Text(
                                  item.isAccountActive
                                      ? 'Desactivar cuenta'
                                      : 'Reactivar cuenta',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Página anterior',
                    onPressed: _page <= 1
                        ? null
                        : () => setState(() {
                            _page--;
                            _accounts = _load();
                          }),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('Página $_page · ${data.total} cuentas'),
                  IconButton(
                    tooltip: 'Página siguiente',
                    onPressed: _page >= data.totalPages
                        ? null
                        : () => setState(() {
                            _page++;
                            _accounts = _load();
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

  bool get _hasFilters =>
      _type != null ||
      _active != null ||
      _localityId != null ||
      _categoryId != null ||
      _available != null ||
      _search.text.isNotEmpty;

  Future<void> _edit(AdminAccount account) async {
    try {
      if (account.type == AdminAccountType.client) {
        final user = AdminUser.fromJson(await _repository.user(account.id));
        if (!mounted) return;
        final changes = await showDialog<Map<String, Object?>>(
          context: context,
          builder: (context) => _AccountUserEditDialog(user: user),
        );
        if (changes == null || !mounted) return;
        await _usersRepository.update(
          user.id,
          changes,
          context.read<AdminSession>().csrfToken,
        );
      } else {
        final profileId = account.providerProfile?.id;
        if (profileId == null) {
          throw const ApiFailure(
            null,
            'No se encontró el perfil del prestador.',
          );
        }
        final provider = await _providersRepository.get(profileId);
        final categories = await _categories;
        if (!mounted) return;
        final changes = await showDialog<Map<String, Object?>>(
          context: context,
          builder: (context) => _AccountProviderEditDialog(
            provider: provider,
            categories: categories,
          ),
        );
        if (changes == null || !mounted) return;
        await _providersRepository.update(
          provider.id,
          changes,
          context.read<AdminSession>().csrfToken,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cambios guardados.')));
      _refresh();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _toggleStatus(AdminAccount account) async {
    final activate = !account.isAccountActive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(activate ? 'Reactivar cuenta' : 'Desactivar cuenta'),
        content: Text(
          activate
              ? '¿Reactivar la cuenta de ${account.fullName}?'
              : 'Se cerrarán las sesiones activas de ${account.fullName}. ¿Continuar?',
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
      await _usersRepository.setActive(
        account.id,
        activate,
        context.read<AdminSession>().csrfToken,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            activate ? 'Cuenta reactivada.' : 'Cuenta desactivada.',
          ),
        ),
      );
      _refresh();
    } catch (error) {
      _showError(error);
    }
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
              : 'No se pudieron guardar los cambios.',
        ),
      ),
    );
  }

  void _clearFilters() {
    _search.clear();
    _type = null;
    _active = null;
    _localityId = null;
    _categoryId = null;
    _available = null;
    _filtersChanged();
  }

  Widget _dropdown(
    String label,
    String? value,
    List<(String, String)> options,
    ValueChanged<String?> onChanged,
  ) => DropdownButton<String?>(
    value: value,
    hint: Text(label),
    items: [
      DropdownMenuItem<String?>(value: null, child: Text(label)),
      for (final option in options)
        DropdownMenuItem<String?>(value: option.$1, child: Text(option.$2)),
    ],
    onChanged: onChanged,
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ],
    ),
  );
}

class _AccountUserEditDialog extends StatefulWidget {
  const _AccountUserEditDialog({required this.user});
  final AdminUser user;

  @override
  State<_AccountUserEditDialog> createState() => _AccountUserEditDialogState();
}

class _AccountUserEditDialogState extends State<_AccountUserEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(text: widget.user.firstName);
  late final _lastName = TextEditingController(text: widget.user.lastName);
  late final _phone = TextEditingController(text: widget.user.phone ?? '');

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Editar usuario'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: AdminFormLayout(
          groups: [
            [
              TextFormField(
                controller: _firstName,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: _required,
              ),
              TextFormField(
                controller: _lastName,
                decoration: const InputDecoration(labelText: 'Apellido'),
                validator: _required,
              ),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                validator: _required,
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
      FilledButton(onPressed: _save, child: const Text('Guardar')),
    ],
  );

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio'
      : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, <String, Object?>{
      'firstName': _firstName.text.trim(),
      'lastName': _lastName.text.trim(),
      'phone': _phone.text.trim(),
    });
  }
}

class _AccountProviderEditDialog extends StatefulWidget {
  const _AccountProviderEditDialog({
    required this.provider,
    required this.categories,
  });
  final AdminProvider provider;
  final List<AdminAccountCategory> categories;

  @override
  State<_AccountProviderEditDialog> createState() =>
      _AccountProviderEditDialogState();
}

class _AccountProviderEditDialogState
    extends State<_AccountProviderEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(
    text: widget.provider.firstName,
  );
  late final _lastName = TextEditingController(text: widget.provider.lastName);
  late final _phone = TextEditingController(text: widget.provider.phone ?? '');
  late final _bio = TextEditingController(text: widget.provider.bio ?? '');
  late final _experience = TextEditingController(
    text: widget.provider.experienceYears.toString(),
  );
  late final _minimumPrice = TextEditingController(
    text: widget.provider.minPrice?.toString() ?? '',
  );
  late String _categoryId = widget.provider.primaryCategory.id;
  late bool _isMatriculado = widget.provider.isMatriculado;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _bio.dispose();
    _experience.dispose();
    _minimumPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Editar ficha del prestador'),
    content: SizedBox(
      width: 500,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: AdminFormLayout(
            groups: [
              [
                TextFormField(
                  controller: _firstName,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: _required,
                ),
                TextFormField(
                  controller: _lastName,
                  decoration: const InputDecoration(labelText: 'Apellido'),
                  validator: _required,
                ),
                TextFormField(
                  controller: _phone,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  validator: _required,
                ),
              ],
              [
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Categoría principal',
                  ),
                  items: [
                    for (final category in widget.categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _categoryId = value);
                  },
                ),
                TextFormField(
                  controller: _bio,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Descripción profesional',
                  ),
                ),
                TextFormField(
                  controller: _experience,
                  decoration: const InputDecoration(
                    labelText: 'Años de experiencia',
                  ),
                  keyboardType: TextInputType.number,
                  validator: _nonNegativeInteger,
                ),
                TextFormField(
                  controller: _minimumPrice,
                  decoration: const InputDecoration(
                    labelText: 'Precio mínimo (ARS)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: _optionalNonNegativeInteger,
                ),
                CheckboxListTile(
                  value: _isMatriculado,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Está matriculado'),
                  onChanged: (value) =>
                      setState(() => _isMatriculado = value ?? false),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _save, child: const Text('Guardar')),
    ],
  );

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio'
      : null;
  String? _nonNegativeInteger(String? value) =>
      int.tryParse(value ?? '') == null || int.parse(value!) < 0
      ? 'Ingresá un número entero válido'
      : null;
  String? _optionalNonNegativeInteger(String? value) =>
      value == null ||
          value.trim().isEmpty ||
          (int.tryParse(value) != null && int.parse(value) >= 0)
      ? null
      : 'Ingresá un número entero válido';

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, <String, Object?>{
      'user': {
        'firstName': _firstName.text.trim(),
        'lastName': _lastName.text.trim(),
        'phone': _phone.text.trim(),
      },
      'profile': {
        'primaryCategoryId': _categoryId,
        'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
        'experienceYears': int.parse(_experience.text),
        'minPrice': _minimumPrice.text.trim().isEmpty
            ? null
            : int.parse(_minimumPrice.text),
        'isMatriculado': _isMatriculado,
      },
    });
  }
}
