import 'package:flutter/material.dart';


import 'package:provider/provider.dart';

import '../../../app/layout/admin_data_table.dart';
import '../../../app/layout/admin_page_header.dart';
import '../../../app/layout/admin_list_workspace.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../data/localities_remote_data_source.dart';
import '../data/localities_repository.dart';
import '../models/admin_locality.dart';

class LocalitiesPage extends StatefulWidget {
  const LocalitiesPage({super.key});
  @override
  State<LocalitiesPage> createState() => _LocalitiesPageState();
}

class _LocalitiesPageState extends State<LocalitiesPage> {
  late final LocalitiesRepository _repository;
  late Future<List<AdminLocality>> _localities;
  @override
  void initState() {
    super.initState();
    _repository = LocalitiesRepository(
      LocalitiesRemoteDataSource(context.read<ApiClient>()),
    );
    _localities = _repository.list();
  }

  void _refresh() => setState(() => _localities = _repository.list());
  @override
  Widget build(BuildContext context) => AdminListPage(
    title: 'Localidades habilitadas',
    children: [
      AdminPageHeader(
        section: 'Gestión',
        title: 'Localidades',
        description: 'Localidades habilitadas para operar en TooApp.',
        icon: Icons.location_city_outlined,
        trailing: IconButton.filledTonal(
          tooltip: 'Actualizar',
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
        ),
      ),
      const SizedBox(height: 24),
      FutureBuilder<List<AdminLocality>>(
        future: _localities,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            );
          if (snapshot.hasError) {
            if (snapshot.error is ApiFailure &&
                (snapshot.error! as ApiFailure).isUnauthorized)
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => context.read<AdminSession>().expire(),
              );
            return _LocalityMessage(
              snapshot.error is ApiFailure
                  ? (snapshot.error! as ApiFailure).message
                  : 'No se pudieron cargar las localidades.',
              _refresh,
            );
          }
          final items = snapshot.requireData;
          if (items.isEmpty)
            return const _LocalityMessage('No hay localidades habilitadas.');
          return AdminDataTable(
            columns: const [
              DataColumn(label: Text('Localidad')),
              DataColumn(label: Text('Identificador')),
              DataColumn(label: Text('Estado')),
            ],
            rows: [
              for (final item in items)
                DataRow(
                  cells: [
                    DataCell(Text(item.name)),
                    DataCell(Text(item.slug)),
                    const DataCell(
                      AdminStatusBadge(label: 'Habilitada', positive: true),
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

class _LocalityMessage extends StatelessWidget {
  const _LocalityMessage(this.text, [this.retry]);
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
