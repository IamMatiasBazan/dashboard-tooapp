import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/layout/admin_data_table.dart';
import '../../../app/layout/admin_list_workspace.dart';
import '../../../app/layout/admin_page_header.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../data/lifecycle_admin_repository.dart';
import '../models/lifecycle_admin.dart';

class PaymentsPage extends StatefulWidget {
  const PaymentsPage({super.key});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  late final LifecycleAdminRepository _repository;
  late Future<LifecyclePaymentPage> _payments;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _repository = LifecycleAdminRepository(context.read<ApiClient>());
    _payments = _load();
  }

  Future<LifecyclePaymentPage> _load() => _repository.payments(_page);

  void _refresh() => setState(() {
    _payments = _load();
  });

  @override
  Widget build(BuildContext context) => AdminListPage(
    title: 'Pagos',
    onRefresh: _refresh,
    children: [
      AdminPageHeader(
        section: 'Principal',
        title: 'Pagos',
        description: 'Consulta los pagos e importes informados por el sistema.',
        icon: Icons.payments_outlined,
      ),
      const SizedBox(height: 24),
      FutureBuilder<LifecyclePaymentPage>(
        future: _payments,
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
            return _PaymentsMessage(
              message: snapshot.error is ApiFailure
                  ? (snapshot.error! as ApiFailure).message
                  : 'No se pudieron cargar los pagos.',
              onRetry: _refresh,
            );
          }
          final data = snapshot.requireData;
          if (data.items.isEmpty) {
            return const _PaymentsMessage(
              message: 'Todavía no hay pagos registrados.',
            );
          }
          return Column(
            children: [
              AdminDataTable(
                columns: const [
                  DataColumn(label: Text('Checkout')),
                  DataColumn(label: Text('Prestador')),
                  DataColumn(label: Text('Estado')),
                  DataColumn(label: Text('Importe')),
                  DataColumn(label: Text('Pago externo')),
                  DataColumn(label: Text('Seguimiento')),
                ],
                rows: data.items
                    .map(
                      (payment) => DataRow(
                        cells: [
                          DataCell(SelectableText(payment.id)),
                          DataCell(SelectableText(payment.providerId)),
                          DataCell(Text(payment.status)),
                          DataCell(Text(payment.formattedAmount)),
                          DataCell(Text(payment.externalId ?? '—')),
                          DataCell(
                            Text(
                              payment.requiresReview ? 'Revisar' : 'Sin alerta',
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Página $_page · ${data.total} pagos'),
                  IconButton(
                    tooltip: 'Página anterior',
                    onPressed: _page > 1
                        ? () => setState(() {
                            _page--;
                            _payments = _load();
                          })
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Página siguiente',
                    onPressed: _page * 20 < data.total
                        ? () => setState(() {
                            _page++;
                            _payments = _load();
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
}

class _PaymentsMessage extends StatelessWidget {
  const _PaymentsMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ],
      ),
    ),
  );
}
