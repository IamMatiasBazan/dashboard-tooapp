import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/session/session_controller.dart';
import '../../core/theme/admin_theme.dart';

class AdminScaffold extends StatelessWidget {
  const AdminScaffold({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static const _groups = <_NavigationGroup>[
    _NavigationGroup('Principal', [
      _NavigationItem('Principal', 'Inicio', '/', Icons.home_outlined),
      _NavigationItem(
        'Principal',
        'Pagos',
        '/payments',
        Icons.payments_outlined,
      ),
    ]),
    _NavigationGroup('Personas', [
      _NavigationItem(
        'Personas',
        'Cuentas de usuario',
        '/accounts',
        Icons.people_outline,
      ),
      _NavigationItem(
        'Personas',
        'Revisión de prestadores',
        '/provider-reviews',
        Icons.fact_check_outlined,
      ),
      _NavigationItem('Personas', 'Reportes', '/reports', Icons.flag_outlined),
      _NavigationItem(
        'Personas',
        'Reseñas en desacuerdo',
        '/review-disputes',
        Icons.star_outline,
      ),
    ]),
    _NavigationGroup('Gestión', [
      _NavigationItem(
        'Gestión',
        'Configuración general',
        '/settings',
        Icons.settings_outlined,
      ),
      _NavigationItem(
        'Gestión',
        'Categorías',
        '/categories',
        Icons.category_outlined,
      ),
      _NavigationItem(
        'Gestión',
        'Localidades',
        '/localities',
        Icons.location_city_outlined,
      ),
      _NavigationItem(
        'Gestión',
        'Membresías',
        '/memberships',
        Icons.card_membership_outlined,
      ),
    ]),
  ];

  static List<_NavigationItem> get _items =>
      _groups.expand((group) => group.items).toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < AdminTheme.desktopBreakpoint;
    final items = _items;
    final selectedIndex = items.indexWhere((item) => item.path == location);
    final selected = selectedIndex < 0 ? items.first : items[selectedIndex];
    final session = context.watch<AdminSession>();

    if (compact) {
      return Scaffold(
        backgroundColor: AdminTheme.canvas,
        appBar: AppBar(
          toolbarHeight: AdminTheme.compactAppBarHeight,
          title: Text(
            '${selected.section} > ${selected.label}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        drawer: SizedBox(
          width: MediaQuery.sizeOf(context).width.clamp(280.0, 360.0),
          child: _navigationDrawer(
            context,
            selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
            compact: true,
            session: session,
          ),
        ),
        body: SafeArea(child: child),
      );
    }

    return Scaffold(
      backgroundColor: AdminTheme.canvas,
      body: SafeArea(
        child: Row(
          children: [
            SizedBox(
              width: 264,
              child: _navigationDrawer(
                context,
                selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
                compact: false,
                session: session,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DesktopTopBar(
                    current: selected,
                    displayName: session.displayName,
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navigationDrawer(
    BuildContext context, {
    required int selectedIndex,
    required bool compact,
    required AdminSession session,
  }) => Drawer(
    backgroundColor: AdminTheme.surface,
    elevation: 0,
    child: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 20, 20),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/branding/too-wordmark.png',
                        width: 58,
                        height: 36,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Administración',
                          style: TextStyle(
                            color: Color(0xFF171719),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final group in _groups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 18, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        group.label.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AdminTheme.brand,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                  for (final item in group.items)
                    Semantics(
                      selected: _items.indexOf(item) == selectedIndex,
                      button: true,
                      child: ListTileTheme(
                        iconColor: AdminTheme.textMuted,
                        textColor: const Color(0xFF171719),
                        selectedColor: AdminTheme.brand,
                        child: ListTile(
                          selected: _items.indexOf(item) == selectedIndex,
                          selectedTileColor: AdminTheme.brandSoft,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                          ),
                          leading: Icon(item.icon),
                          title: Text(
                            item.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            if (compact) Navigator.of(context).pop();
                            context.go(item.path);
                          },
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Divider(color: AdminTheme.border),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: ListTileTheme(
              iconColor: AdminTheme.textMuted,
              textColor: const Color(0xFF171719),
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Cerrar sesión'),
                onTap: session.logout,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({required this.current, required this.displayName});

  final _NavigationItem current;
  final String? displayName;

  @override
  Widget build(BuildContext context) => Container(
    height: AdminTheme.desktopAppBarHeight,
    padding: const EdgeInsets.symmetric(horizontal: 28),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: AdminTheme.border)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            label: 'Ruta actual',
            child: Row(
              children: [
                Text(current.section),
                const Icon(Icons.chevron_right, size: 18),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    current.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (displayName != null && displayName!.isNotEmpty) ...[
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 16,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              displayName!.substring(0, 1).toUpperCase(),
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(width: 10),
          Text(displayName!, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(width: 12),
        ],
      ],
    ),
  );
}

class _NavigationGroup {
  const _NavigationGroup(this.label, this.items);

  final String label;
  final List<_NavigationItem> items;
}

class _NavigationItem {
  const _NavigationItem(this.section, this.label, this.path, this.icon);

  final String section;
  final String label;
  final String path;
  final IconData icon;
}
