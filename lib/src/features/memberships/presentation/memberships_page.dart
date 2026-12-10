import 'package:flutter/material.dart';


import 'package:provider/provider.dart';

import '../../../app/layout/admin_data_table.dart';
import '../../../app/layout/admin_page_header.dart';
import '../../../app/layout/admin_list_workspace.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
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

  @override
  void initState() {
    super.initState();
    _repository = MembershipsRepository(
      MembershipsRemoteDataSource(context.read<ApiClient>()),
    );
    _data = _repository.load(includeArchived: false);
  }

  void _refresh() =>
      setState(() => _data = _repository.load(includeArchived: false));

  @override
  Widget build(BuildContext context) => AdminListPage(
    title: 'Niveles de membresía',
    children: [
      AdminPageHeader(
        section: 'GestiÃ³n',
        title: 'MembresÃ­as',
        description:
            'Consulta los niveles y actualiza su descripciÃ³n y precio.',
        icon: Icons.card_membership_outlined,
        trailing: IconButton.filledTonal(
          tooltip: 'Actualizar niveles',
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
        ),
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
                  : 'No se pudieron cargar las membresÃ­as.',
              retry: _refresh,
            );
          }
          final tiers = snapshot.requireData.tiers
              .where((tier) => !tier.isArchived)
              .toList();
          if (tiers.isEmpty)
            return const _Message(text: 'No hay niveles activos.');
          return AdminDataTable(
            columns: const [
              DataColumn(label: Text('MembresÃ­a')),
              DataColumn(label: Text('DescripciÃ³n')),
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
                            : 'Sin descripciÃ³n',
                      ),
                    ),
                    DataCell(Text('AR\$ ${tier.price}')),
                    DataCell(
                      IconButton(
                        tooltip: 'Editar descripciÃ³n y precio',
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
    try {
      await _repository.update(
        tier.id,
        description: input.description,
        price: input.price,
        csrfToken: context.read<AdminSession>().csrfToken,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('MembresÃ­a actualizada.')));
      _refresh();
    } catch (error) {
      if (error is ApiFailure && error.isUnauthorized)
        context.read<AdminSession>().expire();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ApiFailure ? error.message : 'No se pudo guardar.',
            ),
          ),
        );
    }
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
  late final _price = TextEditingController(text: widget.tier.price.toString());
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
              decoration: const InputDecoration(labelText: 'DescripciÃ³n'),
              maxLength: 255,
            ),
            TextFormField(
              controller: _price,
              decoration: const InputDecoration(
                labelText: 'Precio entero (AR\$)',
              ),
              keyboardType: TextInputType.number,
              validator: (value) =>
                  int.tryParse(value ?? '') == null || int.parse(value!) < 0
                  ? 'IngresÃ¡ un entero no negativo'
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
              int.parse(_price.text),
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
