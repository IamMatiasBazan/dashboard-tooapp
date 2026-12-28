import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../data/reviews_remote_data_source.dart';
import '../models/admin_review.dart';

class ReviewDisputesPage extends StatefulWidget {
  const ReviewDisputesPage({super.key});

  @override
  State<ReviewDisputesPage> createState() => _ReviewDisputesPageState();
}

class _ReviewDisputesPageState extends State<ReviewDisputesPage> {
  late final ReviewsRemoteDataSource _source;
  late Future<AdminReviewPage> _page;
  int _number = 1;

  @override
  void initState() {
    super.initState();
    _source = ReviewsRemoteDataSource(context.read<ApiClient>());
    _page = _load();
  }

  Future<AdminReviewPage> _load() =>
      _source.list(AdminReviewFilters(dispute: true, page: _number));

  void _refresh([int? page]) {
    setState(() {
      _number = page ?? 1;
      _page = _load();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reseñas en desacuerdo',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Consultá las declaraciones registradas. Estos casos no generan tareas obligatorias.',
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => _refresh(),
            child: const Text('Actualizar'),
          ),
          Expanded(
            child: FutureBuilder<AdminReviewPage>(
              future: _page,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'No se pudieron cargar los desacuerdos. ${snapshot.error}',
                    ),
                  );
                }
                final page = snapshot.data;
                if (page == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (page.items.isEmpty) {
                  return const Center(child: Text('No hay desacuerdos.'));
                }
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        children: [
                          for (final review in page.items)
                            Card(
                              child: ListTile(
                                title: Text(
                                  '${review.author.fullName} · ${review.rating ?? '—'}/5',
                                ),
                                subtitle: Text(
                                  'Cliente: ${review.target.fullName}\n'
                                  'En desacuerdo · ${review.createdAt?.toLocal().toString().split(' ').first ?? 'Sin fecha'}\n'
                                  '${review.comment?.isNotEmpty == true ? review.comment : 'Sin comentario'}',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: _number > 1
                              ? () => _refresh(_number - 1)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text('Página $_number de ${page.totalPages}'),
                        IconButton(
                          onPressed: _number < page.totalPages
                              ? () => _refresh(_number + 1)
                              : null,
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
      ),
    ),
  );
}
