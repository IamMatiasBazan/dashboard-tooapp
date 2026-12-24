import '../../../core/utils/admin_amount.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/admin_theme.dart';

import 'package:provider/provider.dart';

import '../../../app/layout/admin_data_table.dart';
import '../../../app/layout/admin_page_header.dart';
import '../../../app/layout/admin_list_workspace.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/utils/admin_mutation.dart';
import '../data/memberships_remote_data_source.dart';
import '../data/memberships_repository.dart';
import '../models/admin_membership.dart';
import 'membership_coin.dart';

class MembershipsPage extends StatefulWidget {
  const MembershipsPage({super.key});
  @override
  State<MembershipsPage> createState() => _MembershipsPageState();
}

class _MembershipsPageState extends State<MembershipsPage> {
  late final MembershipsRepository _repository;
  late Future<AdminMembershipData> _data;
  final _mutationRunner = AdminMutationRunner();

  @override
  void initState() {
    super.initState();
    _repository = MembershipsRepository(
      MembershipsRemoteDataSource(context.read<ApiClient>()),
    );
    _data = _repository.load(includeArchived: false);
  }

  Future<AdminMembershipData> _refresh() async {
    final loading = _repository.load(includeArchived: false);
    setState(() {
      _data = loading;
    });
    return loading;
  }

  @override
  Widget build(BuildContext context) => AdminListPage(
    title: 'Niveles de membresía',
    onRefresh: _refresh,
    children: [
      AdminPageHeader(
        section: 'Gestión',
        title: 'Membresías',
        description:
            'Consulta los niveles y actualiza su descripción y precio.',
        icon: Icons.card_membership_outlined,
      ),
      const SizedBox(height: 24),
      FutureBuilder<AdminMembershipData>(
        future: _data,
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
              text: snapshot.error is ApiFailure
                  ? (snapshot.error! as ApiFailure).message
                  : 'No se pudieron cargar las membresías.',
              retry: _refresh,
            );
          }
          final tiers = snapshot.requireData.tiers
              .where((tier) => !tier.isArchived)
              .toList();
          if (tiers.isEmpty) {
            return const _Message(text: 'No hay niveles activos.');
          }
          return AdminDataTable(
            columns: const [
              DataColumn(label: Text('Membresía')),
              DataColumn(label: Text('Descripción')),
              DataColumn(label: Text('Precio')),
              DataColumn(label: Text('')),
            ],
            rows: [
              for (final tier in tiers)
                DataRow(
                  cells: [
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MembershipCoin(code: tier.code),
                          const SizedBox(width: 10),
                          Text(tier.name),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(
                        tier.description?.isNotEmpty == true
                            ? tier.description!
                            : 'Sin descripción',
                      ),
                    ),
                    DataCell(Text('AR\$ ${formatAdminAmount(tier.price)}')),
                    DataCell(
                      IconButton(
                        tooltip: 'Editar descripción y precio',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _edit(tier),
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    ],
  );

  Future<void> _edit(AdminMembershipTier tier) async {
    final input = await showDialog<_TierInput>(
      context: context,
      builder: (_) => _TierEditDialog(tier: tier),
    );
    if (input == null || !mounted) return;
    late final AdminMembershipTier saved;
    final result = await _mutationRunner.run(
      save: () async {
        saved = await _repository.update(
          tier.id,
          description: input.description,
          price: input.price,
          csrfToken: context.read<AdminSession>().csrfToken,
        );
        if (saved.price != input.price ||
            saved.description != input.description) {
          throw StateError('El servidor no confirmó los valores enviados.');
        }
      },
      refresh: () async {
        if (!mounted) return;
        final data = await _refresh();
        if (!data.tiers.any(
          (tier) =>
              tier.id == saved.id &&
              tier.price == saved.price &&
              tier.description == saved.description,
        )) {
          throw StateError('La lista todavía no refleja la edición.');
        }
      },
    );
    if (!mounted || result.status == AdminMutationStatus.alreadyRunning) {
      return;
    }
    if (result.status == AdminMutationStatus.savedRefreshFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'El servidor guardó el cambio, pero la lista aún no lo confirma. Volvé a actualizar.',
          ),
        ),
      );
      return;
    }
    if (result.status == AdminMutationStatus.saveFailed) {
      final error = result.error!;
      if (error is ApiFailure && error.isUnauthorized) {
        context.read<AdminSession>().expire();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiFailure ? error.message : 'No se pudo guardar.',
          ),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AdminTheme.brand,
        content: Text(
          'Membresía actualizada.',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class _TierInput {
  const _TierInput(this.description, this.price);
  final String? description;
  final int price;
}

class _TierEditDialog extends StatefulWidget {
  const _TierEditDialog({required this.tier});
  final AdminMembershipTier tier;
  @override
  State<_TierEditDialog> createState() => _TierEditDialogState();
}

class _TierEditDialogState extends State<_TierEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _description = TextEditingController(
    text: widget.tier.description ?? '',
  );
  late final _price = TextEditingController(text: formatAdminAmount(widget.tier.price));
  @override
  void dispose() {
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Editar ${widget.tier.name}'),
    content: Form(
      key: _formKey,
      child: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLength: 255,
            ),
            TextFormField(
              controller: _price,
              inputFormatters: const [AdminAmountFormatter()],
              decoration: const InputDecoration(
                labelText: 'Precio entero (AR\$)',
              ),
              keyboardType: TextInputType.number,
              validator: (value) =>
                  parseAdminAmount(value ?? '') == null || parseAdminAmount(value!)! < 0
                  ? 'Ingresá un entero no negativo'
                  : null,
            ),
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
            _TierInput(
              _description.text.trim().isEmpty
                  ? null
                  : _description.text.trim(),
              parseAdminAmount(_price.text)!,
            ),
          );
        },
        child: const Text('Guardar'),
      ),
    ],
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.retry});
  final String text;
  final VoidCallback? retry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        Text(text),
        if (retry != null)
          TextButton(onPressed: retry, child: const Text('Reintentar')),
      ],
    ),
  );
}
