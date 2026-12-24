import '../../../core/utils/admin_amount.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/admin_theme.dart';

import 'package:provider/provider.dart';

import '../../../app/layout/admin_data_table.dart';
import '../../../app/layout/admin_form_layout.dart';
import '../../../app/layout/admin_list_workspace.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/utils/command_id.dart';
import '../data/admin_accounts_remote_data_source.dart';
import '../data/admin_accounts_repository.dart';
import '../models/admin_account.dart';
import '../../users/data/users_remote_data_source.dart';
import '../../users/data/users_repository.dart';
import '../../users/models/admin_user.dart';
import '../../providers/data/providers_remote_data_source.dart';
import '../../providers/data/providers_repository.dart';
import '../../providers/models/admin_provider.dart';
import '../../reviews/data/reviews_remote_data_source.dart';
import '../../reviews/models/admin_review.dart';
import '../../availability/data/availability_remote_data_source.dart';
import '../../availability/models/admin_provider_availability.dart';
import '../../lifecycle_admin/data/lifecycle_admin_repository.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key, this.initialAccountType});

  final String? initialAccountType;
  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  final _search = TextEditingController();
  Timer? _searchTimer;
  String _appliedSearch = '';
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
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<AdminAccountPage> _load() => _repository.list(
    AdminAccountFilters(
      search: _appliedSearch,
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

  Future<void> _refresh() async {
    final loading = _load();
    setState(() {
      _accounts = loading;
    });
    await loading;
  }

  void _searchChanged(String value) {
    _searchTimer?.cancel();
    final query = value.trim();
    final next = query.length >= 3 ? query : '';
    setState(() {});
    if (next == _appliedSearch) return;
    if (next.isEmpty) {
      _filtersChanged();
      return;
    }
    _searchTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _filtersChanged();
    });
  }

  void _filtersChanged() => setState(() {
    _searchTimer?.cancel();
    final query = _search.text.trim();
    _appliedSearch = query.length >= 3 ? query : '';
    _page = 1;
    _accounts = _load();
  });

  @override
  Widget build(BuildContext context) => ListView(
    padding: AdminTheme.pagePadding(context),
    children: [
      AdminListWorkspace(
        title: 'Cuentas de usuario',
        onRefresh: _refresh,
        search: TextField(
          controller: _search,
          maxLength: 100,
          buildCounter: (
            _, {
            required currentLength,
            required isFocused,
            maxLength,
          }) => null,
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
          onChanged: _searchChanged,
          onSubmitted: (_) => _filtersChanged(),
        ),
        filters: Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'ALL', label: Text('Todos')),
                ButtonSegment(value: 'CLIENT', label: Text('Usuarios')),
                ButtonSegment(value: 'PROVIDER', label: Text('Prestadores')),
              ],
              selected: {_type ?? 'ALL'},
              onSelectionChanged: (selection) {
                _type = selection.first == 'ALL' ? null : selection.first;
                if (_type != 'PROVIDER') _available = null;
                if (_type == 'CLIENT') {
                  _categoryId = null;
                }
                _filtersChanged();
              },
            ),
            _dropdown(
              'Estado',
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
                'Localidad',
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
            if (_type == 'PROVIDER')
              _dropdown(
                'Disponibilidad',
                _available,
                const [('true', 'Disponibles'), ('false', 'No disponibles')],
                (value) {
                  _available = value;
                  _filtersChanged();
                },
              ),
            if (_hasFilters)
              TextButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Limpiar filtros'),
              ),
          ],
        ),
        child: FutureBuilder<AdminAccountPage>(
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
                    DataColumn(label: Text('Acciones')),
                  ],
                  compactRowBuilder: (context, index, _) => _AccountSummaryCard(
                    account: data.items[index],
                    onOpen: () => _details(data.items[index]),
                    onEdit: () => _edit(data.items[index]),
                    onToggleStatus: () => _toggleStatus(data.items[index]),
                  ),
                  rows: [
                    for (final item in data.items)
                      DataRow(
                        onSelectChanged: (_) => _details(item),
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
                            _AccountActions(
                              account: item,
                              onOpen: () => _details(item),
                              onEdit: () => _edit(item),
                              onToggleStatus: () => _toggleStatus(item),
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
      try {
        await _refresh();
      } catch (_) {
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
            'Cambios guardados.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _details(AdminAccount account) async {
    try {
      final api = context.read<ApiClient>();
      AdminProvider? provider;
      String? phone;
      if (account.type == AdminAccountType.provider) {
        final profileId = account.providerProfile?.id;
        if (profileId == null) {
          throw const ApiFailure(
            null,
            'No se encontró el perfil del prestador.',
          );
        }
        provider = await _providersRepository.get(profileId);
        phone = provider.phone;
      } else {
        final user = AdminUser.fromJson(await _repository.user(account.id));
        phone = user.phone;
      }
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => _AccountDetailsDialog(
          account: account,
          phone: phone,
          provider: provider,
          api: api,
          csrfToken: context.read<AdminSession>().csrfToken,
        ),
      );
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _toggleStatus(AdminAccount account) async {
    final activate = !account.isAccountActive;
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(
        title: activate ? 'Reactivar cuenta' : 'Desactivar cuenta',
        message: activate
            ? 'Vas a reactivar la cuenta de ${account.fullName}.'
            : 'Se cerrarán las sesiones activas de ${account.fullName}.',
        maxLength: 1000,
      ),
    );
    if (reason == null || !mounted) return;
    try {
      await _usersRepository.setActive(
        account.id,
        activate,
        context.read<AdminSession>().csrfToken,
        reason: reason,
        commandId: newCommandId(),
      );
      if (!mounted) return;
      try {
        await _refresh();
      } catch (_) {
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
        SnackBar(
          backgroundColor: AdminTheme.brand,
          content: Text(
            activate ? 'Cuenta reactivada.' : 'Cuenta desactivada.',
          ),
        ),
      );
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
  ) => AdminFilterSelect<String>(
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

class _AccountSummaryCard extends StatelessWidget {
  const _AccountSummaryCard({
    required this.account,
    required this.onOpen,
    required this.onEdit,
    required this.onToggleStatus,
  });

  final AdminAccount account;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(AdminTheme.cornerCard),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    account.fullName,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                AdminStatusBadge(
                  label: account.isAccountActive ? 'Activa' : 'Desactivada',
                  positive: account.isAccountActive,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              account.email ?? 'Sin correo',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AdminTheme.textMuted),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
            const SizedBox(height: 6),
            Text(
              account.type == AdminAccountType.client ? 'Usuario' : 'Prestador',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: AdminTheme.brand),
            ),
            const SizedBox(height: 8),
            _AccountActions(
              account: account,
              onOpen: onOpen,
              onEdit: onEdit,
              onToggleStatus: onToggleStatus,
            ),
          ],
        ),
      ),
    ),
  );
}

class _AccountActions extends StatelessWidget {
  const _AccountActions({
    required this.account,
    required this.onOpen,
    required this.onEdit,
    required this.onToggleStatus,
  });

  final AdminAccount account;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      TextButton.icon(
        onPressed: onOpen,
        icon: const Icon(Icons.arrow_forward, size: 18),
        label: const Text('Ver ficha'),
      ),
      IconButton.outlined(
        tooltip: 'Editar',
        onPressed: onEdit,
        icon: const Icon(Icons.edit_outlined, size: 18),
      ),
      PopupMenuButton<String>(
        tooltip: account.type == AdminAccountType.client
            ? 'Más acciones de usuario'
            : 'Más acciones de prestador',
        onSelected: (action) {
          if (action == 'status') onToggleStatus();
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'status',
            child: Text(
              account.isAccountActive
                  ? 'Desactivar cuenta'
                  : 'Reactivar cuenta',
            ),
          ),
        ],
      ),
    ],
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
  final _reason = TextEditingController();
  late final _bio = TextEditingController(text: widget.provider.bio ?? '');
  late final _experience = TextEditingController(
    text: widget.provider.experienceYears.toString(),
  );
  late final _minimumPrice = TextEditingController(
    text: widget.provider.minPrice == null ? '' : formatAdminAmount(widget.provider.minPrice!),
  );
  late String? _categoryId = widget.provider.primaryCategory?.id;
  late bool _isMatriculado = widget.provider.isMatriculado;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _reason.dispose();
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
                  inputFormatters: const [AdminAmountFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Precio mínimo (ARS)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: _optionalNonNegativeInteger,
                ),
                TextFormField(
                  controller: _reason,
                  maxLines: 2,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Motivo del cambio',
                  ),
                  validator: _required,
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
      'reason': _reason.text.trim(),
      'user': {
        'firstName': _firstName.text.trim(),
        'lastName': _lastName.text.trim(),
        'phone': _phone.text.trim(),
      },
      'profile': {
        if (_categoryId != null) 'primaryCategoryId': _categoryId,
        'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
        'experienceYears': int.parse(_experience.text),
        'minPrice': _minimumPrice.text.trim().isEmpty
            ? null
            : parseAdminAmount(_minimumPrice.text),
        'isMatriculado': _isMatriculado,
      },
    });
  }
}

class _AccountDetailsDialog extends StatefulWidget {
  const _AccountDetailsDialog({
    required this.account,
    required this.phone,
    required this.provider,
    required this.api,
    required this.csrfToken,
  });
  final AdminAccount account;
  final String? phone;
  final AdminProvider? provider;
  final ApiClient api;
  final String? csrfToken;
  @override
  State<_AccountDetailsDialog> createState() => _AccountDetailsDialogState();
}

class _AccountDetailsDialogState extends State<_AccountDetailsDialog> {
  late final LifecycleAdminRepository _lifecycleRepository =
      LifecycleAdminRepository(widget.api);
  late Future<AdminProviderAvailability?> _availability;
  late Future<AdminReviewPage?> _reviews;
  int _page = 1;
  bool _extendingTrial = false;
  bool _refreshingTrial = false;
  DateTime? _trialEndsAt;
  String? _trialRefreshError;
  String? _trialExtensionPayload;
  String? _trialExtensionCommandId;
  @override
  void initState() {
    super.initState();
    _trialEndsAt = widget.provider?.trialEndsAt;
    _availability = _loadAvailability();
    _reviews = _loadReviews();
  }

  Future<AdminProviderAvailability?> _loadAvailability() async {
    final profile = widget.account.providerProfile;
    if (profile == null) return null;
    return AvailabilityRemoteDataSource(widget.api).get(profile.id);
  }

  Future<AdminReviewPage?> _loadReviews() async {
    final profile = widget.account.providerProfile;
    if (profile == null) return null;
    return ReviewsRemoteDataSource(
      widget.api,
    ).list(AdminReviewFilters(providerId: profile.id, page: _page, limit: 10));
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final isProvider = widget.account.type == AdminAccountType.provider;
    return AlertDialog(
      title: Text(widget.account.fullName),
      content: SizedBox(
        width: 700,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.account.email ?? 'Sin correo'),
              Text(
                'Estado: ${widget.account.isAccountActive ? 'Activa' : 'Desactivada'}',
              ),
              if (widget.phone case final phone?) Text('Teléfono: $phone'),
              if (isProvider && provider != null) ...[
                const Divider(height: 28),
                Text(
                  'Ficha del prestador',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'Rubro: ${provider.primaryCategory?.name ?? 'Sin categoría'}',
                ),
                Text(
                  'Localidad: ${provider.locality?.name ?? 'Sin localidad'}',
                ),
                Text(
                  'Membresía: ${provider.membershipTierName ?? 'Sin asignar'}',
                ),
                Text('Inicio del trial: ${_date(provider.trialStartedAt)}'),
                Text('Vencimiento del trial: ${_date(_trialEndsAt)}'),
                if (_trialRefreshError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _trialRefreshError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _refreshingTrial
                        ? null
                        : () => _refreshTrial(provider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar lectura'),
                  ),
                ],
                if (provider.paidUntil != null)
                  Text('Cobertura paga hasta: ${_date(provider.paidUntil)}'),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed:
                        _extendingTrial ||
                            _refreshingTrial ||
                            provider.trialStartedAt == null ||
                            _trialEndsAt == null ||
                            provider.paidUntil != null
                        ? null
                        : () => _extendTrial(provider),
                    icon: const Icon(Icons.event_repeat_outlined),
                    label: Text(
                      _extendingTrial ? 'Guardando…' : 'Extender trial',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Disponibilidad',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                FutureBuilder<AdminProviderAvailability?>(
                  future: _availability,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LinearProgressIndicator();
                    }
                    if (snapshot.hasError) {
                      return Text(
                        'No se pudo cargar la disponibilidad: ${snapshot.error}',
                      );
                    }
                    final value = snapshot.data;
                    if (value == null) {
                      return const Text('Sin datos de disponibilidad.');
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          value.isAvailable ? 'Disponible' : 'No disponible',
                        ),
                        Text(
                          'Localidad: ${value.locality?.name ?? 'Sin localidad'}',
                        ),
                        Text('Fin de jornada: ${_date(value.shiftEndsAt)}'),
                        Text('Último pulso: ${_date(value.lastPulseAt)}'),
                      ],
                    );
                  },
                ),
                const Divider(height: 28),
                Text(
                  'Reseñas recibidas',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                FutureBuilder<AdminReviewPage?>(
                  future: _reviews,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LinearProgressIndicator();
                    }
                    if (snapshot.hasError) {
                      return Text(
                        'No se pudieron cargar las reseñas: ${snapshot.error}',
                      );
                    }
                    final page = snapshot.data;
                    if (page == null || page.items.isEmpty) {
                      return const Text('Todavía no recibió reseñas.');
                    }
                    return Column(
                      children: [
                        for (final review in page.items)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              '${review.author.fullName} · ${review.rating ?? '—'}/5',
                            ),
                            subtitle: Text(
                              '${review.visibility == 'VISIBLE' ? 'Visible' : 'Oculta'} · ${review.comment?.isNotEmpty == true ? review.comment : 'Sin comentario'}',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (action) => action == 'detail'
                                  ? _reviewDetail(review)
                                  : _moderate(review),
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'detail',
                                  child: Text('Ver detalle e historial'),
                                ),
                                PopupMenuItem(
                                  value: 'visibility',
                                  child: Text(
                                    review.visibility == 'VISIBLE'
                                        ? 'Ocultar'
                                        : 'Restaurar',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (page.totalPages > 1)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: _page <= 1
                                    ? null
                                    : () => setState(() {
                                        _page--;
                                        _reviews = _loadReviews();
                                      }),
                                icon: const Icon(Icons.chevron_left),
                              ),
                              Text('Página $_page de ${page.totalPages}'),
                              IconButton(
                                onPressed: _page >= page.totalPages
                                    ? null
                                    : () => setState(() {
                                        _page++;
                                        _reviews = _loadReviews();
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
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }

  String _date(DateTime? value) => value == null
      ? '—'
      : MaterialLocalizations.of(context).formatFullDate(value.toLocal());
  Future<void> _extendTrial(AdminProvider provider) async {
    final currentEnd = _trialEndsAt?.toLocal();
    if (currentEnd == null) return;
    final now = DateTime.now();
    final earliestSelectable = currentEnd.isAfter(now) ? currentEnd : now;
    final date = await showDatePicker(
      context: context,
      initialDate: earliestSelectable,
      firstDate: DateTime(
        earliestSelectable.year,
        earliestSelectable.month,
        earliestSelectable.day,
      ),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentEnd),
    );
    if (time == null || !mounted) return;
    final newEnd = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!newEnd.isAfter(currentEnd) || !newEnd.isAfter(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La nueva fecha debe ser posterior al vencimiento actual.',
          ),
        ),
      );
      return;
    }
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _ReasonDialog(title: 'Motivo de la extensión'),
    );
    if (reason == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar extensión'),
        content: Text(
          'Se extenderá el trial de ${provider.fullName} hasta ${MaterialLocalizations.of(context).formatFullDate(newEnd)}. La API validará que siga siendo elegible.',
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
    final payload =
        '${provider.id}|${newEnd.toUtc().toIso8601String()}|$reason';
    if (_trialExtensionPayload != payload) {
      _trialExtensionPayload = payload;
      _trialExtensionCommandId = newCommandId();
    }
    setState(() => _extendingTrial = true);
    try {
      await _lifecycleRepository.extendTrial(
        provider.id,
        newEnd,
        _trialExtensionCommandId!,
        reason,
      );
      if (!mounted) return;
      _trialExtensionPayload = null;
      _trialExtensionCommandId = null;
      final refreshed = await _refreshTrial(provider);
      if (!refreshed) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'El trial se extendió, pero no se pudo actualizar la ficha.',
              ),
            ),
          );
        }
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AdminTheme.brand,
          content: Text(
            'Trial extendido.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } catch (error) {
      _reportError(error);
    } finally {
      if (mounted) setState(() => _extendingTrial = false);
    }
  }

  Future<bool> _refreshTrial(AdminProvider provider) async {
    if (_refreshingTrial) return false;
    setState(() {
      _refreshingTrial = true;
      _trialRefreshError = null;
    });
    try {
      final persisted = await ProvidersRepository(
        ProvidersRemoteDataSource(widget.api),
      ).get(provider.id);
      if (!mounted) return false;
      setState(() {
        _trialEndsAt = persisted.trialEndsAt;
        _refreshingTrial = false;
      });
      return true;
    } catch (error) {
      if (!mounted) return false;
      if (error is ApiFailure && error.isUnauthorized) {
        context.read<AdminSession>().expire();
      }
      setState(() {
        _refreshingTrial = false;
        _trialRefreshError = error is ApiFailure
            ? 'No se pudo actualizar el vencimiento del trial: ${error.message}'
            : 'No se pudo actualizar el vencimiento del trial.';
      });
      return false;
    }
  }

  Future<void> _reviewDetail(AdminReview review) async {
    try {
      final detail = await ReviewsRemoteDataSource(widget.api).get(review.id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Reseña de ${detail.author.fullName}'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Puntaje: ${detail.rating ?? 'Sin puntaje'}'),
                  Text('Visibilidad: ${detail.visibility}'),
                  const SizedBox(height: 8),
                  Text(
                    detail.comment?.isNotEmpty == true
                        ? detail.comment!
                        : 'Sin comentario.',
                  ),
                  const Divider(),
                  const Text('Historial de moderación'),
                  if (detail.auditEvents.isEmpty)
                    const Text('Todavía no hay cambios de moderación.'),
                  for (final event in detail.auditEvents)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(event.action),
                      subtitle: Text(
                        '${event.reason ?? 'Sin motivo'} · ${event.actorName ?? event.actorId}',
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
    } catch (error) {
      _reportError(error);
    }
  }

  Future<void> _moderate(AdminReview review) async {
    final target = review.visibility == 'VISIBLE' ? 'HIDDEN' : 'VISIBLE';
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(),
    );
    if (reason == null || !mounted) return;
    try {
      await ReviewsRemoteDataSource(widget.api)
          .setVisibility(review.id, target, reason, widget.csrfToken);
      if (!mounted) return;
      final refreshed = _loadReviews();
      setState(() => _reviews = refreshed);
      try {
        await refreshed;
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'La moderación se guardó, pero no se pudo actualizar las reseñas.',
            ),
          ),
        );
        return;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AdminTheme.brand,
            content: Text(
              'Moderación guardada y actualizada.',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      }
    } catch (error) {
      _reportError(error);
    }
  }

  void _reportError(Object error) {
    if (!mounted) return;
    if (error is ApiFailure && error.isUnauthorized) {
      context.read<AdminSession>().expire();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error is ApiFailure
              ? error.message
              : 'No se pudo completar la acción.',
        ),
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    this.title = 'Motivo de moderación',
    this.message,
    this.maxLength,
  });
  final String title;
  final String? message;
  final int? maxLength;
  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      minLines: 2,
      maxLines: 4,
      maxLength: widget.maxLength,
      decoration: InputDecoration(
        labelText: 'Motivo',
        helperText: widget.message,
        helperMaxLines: 3,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (_controller.text.trim().isNotEmpty) {
            Navigator.pop(context, _controller.text.trim());
          }
        },
        child: const Text('Confirmar'),
      ),
    ],
  );
}
