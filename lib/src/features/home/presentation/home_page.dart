import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/theme/admin_theme.dart';
import '../data/home_remote_data_source.dart';
import '../data/home_repository.dart';
import '../models/admin_home_summary.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _periodDays = 7;
  bool _sessionExpiryScheduled = false;
  HomeRepository? _repository;
  Future<AdminHomeSummary>? _summary;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository != null) return;
    _repository = HomeRepository(
      HomeRemoteDataSource(context.read<ApiClient>()),
    );
    _summary = _repository!.summary(_periodDays);
  }

  void _selectPeriod(int days) {
    if (_periodDays == days) return;
    setState(() {
      _periodDays = days;
      _summary = _repository!.summary(days);
    });
  }

  void _retry() {
    setState(() {
      _summary = _repository!.summary(_periodDays);
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AdminSession>().displayName;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportWidth = MediaQuery.sizeOf(context).width;
        final padding = viewportWidth < 768
            ? 20.0
            : viewportWidth < 1200
            ? 24.0
            : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(padding, 28, padding, 36),
          children: [
            _HomeHero(displayName: name),
            const SizedBox(height: 24),
            FutureBuilder<AdminHomeSummary>(
              future: _summary,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _LoadingSummary();
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  final failure = snapshot.error;
                  if (failure is ApiFailure &&
                      failure.isUnauthorized &&
                      !_sessionExpiryScheduled) {
                    _sessionExpiryScheduled = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (context.mounted) {
                        context.read<AdminSession>().expire();
                      }
                    });
                  }
                  if (failure is ApiFailure && failure.isForbidden) {
                    return const _AccessDenied();
                  }
                  return _SummaryError(onRetry: _retry, error: snapshot.error);
                }
                return _SummarySections(
                  summary: snapshot.requireData,
                  periodDays: _periodDays,
                  onPeriodChanged: _selectPeriod,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _SummarySections extends StatelessWidget {
  const _SummarySections({
    required this.summary,
    required this.periodDays,
    required this.onPeriodChanged,
  });

  final AdminHomeSummary summary;
  final int periodDays;
  final ValueChanged<int> onPeriodChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _PendingQueue(
        generatedAt: summary.generatedAt,
        items: [
          _QueueItem(
            title: 'Prestadores por verificar',
            value: summary.providersToVerify,
            detail: 'Perfiles que esperan revisión.',
            icon: Icons.verified_user_outlined,
            color: AdminTheme.brand,
            location: '/accounts?accountType=PROVIDER',
          ),
          _QueueItem(
            title: 'Reseñas reportadas',
            value: summary.reportedReviews,
            detail: 'Reseñas con reportes todavía sin resolver.',
            icon: Icons.flag_outlined,
            color: Theme.of(context).colorScheme.error,
            location: '/reports',
          ),
        ],
      ),
      const SizedBox(height: 28),
      _MetricOverview(
        metrics: [
          _Metric(
            title: 'Usuarios registrados',
            value: summary.registeredUsers,
            detail: 'Cuentas de clientes y prestadores.',
            icon: Icons.people_outline,
            color: AdminTheme.brand,
          ),
          _Metric(
            title: 'Prestadores activos',
            value: summary.activeProviders,
            detail: 'Cuenta habilitada, sin depender de disponibilidad.',
            icon: Icons.handyman_outlined,
            color: AdminTheme.success,
          ),
          _Metric(
            title: 'Contactos pendientes',
            value: summary.contactRequests,
            detail: 'Solicitudes nuevas de contacto.',
            icon: Icons.mark_unread_chat_alt_outlined,
            color: AdminTheme.brand,
          ),
        ],
      ),
      const SizedBox(height: 28),
      _RegistrationOverview(
        periodDays: periodDays,
        summary: summary,
        onPeriodChanged: onPeriodChanged,
      ),
    ],
  );
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({required this.displayName});

  final String? displayName;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AdminTheme.brand,
                Color.lerp(AdminTheme.brand, Colors.black, 0.18)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final greeting = displayName == null || displayName!.isEmpty
                  ? 'Bienvenido a TooApp'
                  : 'Hola, $displayName';
              final copy = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TÖÖ ADMIN  /  INICIO',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    greeting,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Atención operativa y actividad de la plataforma, en un solo lugar.',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: Colors.white.withValues(alpha: 0.88)),
                  ),
                ],
              );

              if (constraints.maxWidth < 680) return copy;
              return Row(
                children: [
                  Expanded(child: copy),
                  const SizedBox(width: 24),
                  const _HeroMark(),
                ],
              );
            },
          ),
        ),
        const Positioned(
          right: -72,
          top: -112,
          child: _HeroOrb(size: 260, opacity: 0.08),
        ),
        const Positioned(
          right: 160,
          bottom: -104,
          child: _HeroOrb(size: 190, opacity: 0.06),
        ),
      ],
    ),
  );
}

class _HeroMark extends StatelessWidget {
  const _HeroMark();

  @override
  Widget build(BuildContext context) => Container(
    width: 116,
    height: 116,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(32),
      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Image.asset('assets/branding/too-wordmark.png', fit: BoxFit.contain),
    ),
  );
}

class _HeroOrb extends StatelessWidget {
  const _HeroOrb({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: opacity),
    ),
  );
}

class _PendingQueue extends StatelessWidget {
  const _PendingQueue({required this.generatedAt, required this.items});

  final DateTime generatedAt;
  final List<_QueueItem> items;

  @override
  Widget build(BuildContext context) {
    final hasPending = items.any((item) => item.value > 0);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pendientes por resolver',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasPending
                        ? 'Elegí una bandeja para continuar.'
                        : 'No hay pendientes por resolver.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            _UpdatedPill(generatedAt: generatedAt),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var index = 0; index < items.length; index++) ...[
                _QueueRow(item: items[index]),
                if (index < items.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Divider(height: 1),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _UpdatedPill extends StatelessWidget {
  const _UpdatedPill({required this.generatedAt});

  final DateTime generatedAt;

  @override
  Widget build(BuildContext context) {
    final time = generatedAt.toLocal();
    final label =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AdminTheme.brandSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sync, size: 15, color: AdminTheme.brand),
          const SizedBox(width: 6),
          Text(
            'Actualizado $label',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AdminTheme.brand,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueItem {
  const _QueueItem({
    required this.title,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
    required this.location,
  });

  final String title;
  final int value;
  final String detail;
  final IconData icon;
  final Color color;
  final String location;
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.item});

  final _QueueItem item;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${item.title}: ${item.value}. ${item.detail}',
    child: InkWell(
      onTap: () => context.go(item.location),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(item.icon, color: item.color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.detail,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.value.toString(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: item.value == 0
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : item.color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'pendientes',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    ),
  );
}

class _MetricOverview extends StatelessWidget {
  const _MetricOverview({required this.metrics});

  final List<_Metric> metrics;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Métricas generales',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 760 ? 3 : 1;
                if (columns == 1) {
                  return Column(
                    children: [
                      for (var i = 0; i < metrics.length; i++) ...[
                        if (i > 0) const Divider(height: 28),
                        _MetricBlock(metric: metrics[i]),
                      ],
                    ],
                  );
                }
                return Row(
                  children: [
                    for (var i = 0; i < metrics.length; i++) ...[
                      if (i > 0) const SizedBox(height: 72, child: VerticalDivider()),
                      Expanded(child: _MetricBlock(metric: metrics[i])),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _RegistrationOverview extends StatelessWidget {
  const _RegistrationOverview({
    required this.periodDays,
    required this.summary,
    required this.onPeriodChanged,
  });

  final int periodDays;
  final AdminHomeSummary summary;
  final ValueChanged<int> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nuevos registros',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Período móvil hasta ${_dateLabel(summary.periodEndsAt)}.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
    final selector = SegmentedButton<int>(
      segments: const [
        ButtonSegment(value: 7, label: Text('7 días')),
        ButtonSegment(value: 30, label: Text('30 días')),
      ],
      selected: {periodDays},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) onPeriodChanged(selection.first);
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [header, const SizedBox(height: 12), selector],
              )
            : Row(
                children: [
                  Expanded(child: header),
                  selector,
                ],
              ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth < 560
                  ? Column(
                      children: [
                        _MetricBlock(
                          metric: _Metric(
                            title: 'Nuevos usuarios',
                            value: summary.newUsers,
                            detail: 'Cuentas registradas en $periodDays días.',
                            icon: Icons.person_add_alt_1_outlined,
                            color: AdminTheme.brand,
                          ),
                        ),
                        const Divider(height: 28),
                        _MetricBlock(
                          metric: _Metric(
                            title: 'Nuevos prestadores',
                            value: summary.newProviders,
                            detail: 'Perfiles creados en $periodDays días.',
                            icon: Icons.add_business_outlined,
                            color: AdminTheme.success,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _MetricBlock(
                            metric: _Metric(
                              title: 'Nuevos usuarios',
                              value: summary.newUsers,
                              detail:
                                  'Cuentas registradas en $periodDays días.',
                              icon: Icons.person_add_alt_1_outlined,
                              color: AdminTheme.brand,
                            ),
                          ),
                        ),
                        const SizedBox(height: 72, child: VerticalDivider()),
                        Expanded(
                          child: _MetricBlock(
                            metric: _Metric(
                              title: 'Nuevos prestadores',
                              value: summary.newProviders,
                              detail: 'Perfiles creados en $periodDays días.',
                              icon: Icons.add_business_outlined,
                              color: AdminTheme.success,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '${metric.title}: ${metric.value}. ${metric.detail}',
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: metric.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(metric.icon, color: metric.color, size: 23),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                metric.title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                metric.detail,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          metric.value.toString(),
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: metric.color, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

class _SummaryError extends StatelessWidget {
  const _SummaryError({required this.onRetry, required this.error});

  final VoidCallback onRetry;
  final Object? error;

  String get message {
    final currentError = error;
    if (currentError is ApiFailure) {
      final status = currentError.statusCode;
      return status == null
          ? currentError.message
          : 'El API respondió HTTP $status: ${currentError.message}';
    }
    return 'No se pudo completar la solicitud. Revisá la consola para ver el detalle.';
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.cloud_off_outlined),
          const SizedBox(height: 12),
          Text(
            'No se pudo cargar el resumen.',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(message),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    ),
  );
}

class _AccessDenied extends StatelessWidget {
  const _AccessDenied();

  @override
  Widget build(BuildContext context) => const Card(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline),
          SizedBox(height: 12),
          Text('Acceso denegado'),
          SizedBox(height: 6),
          Text('Tu cuenta no tiene permiso para consultar este resumen.'),
        ],
      ),
    ),
  );
}

class _LoadingSummary extends StatelessWidget {
  const _LoadingSummary();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 240,
    child: Center(child: CircularProgressIndicator()),
  );
}

class _Metric {
  const _Metric({
    required this.title,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String title;
  final int value;
  final String detail;
  final IconData icon;
  final Color color;
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
