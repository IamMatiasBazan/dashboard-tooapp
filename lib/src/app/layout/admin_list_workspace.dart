import 'package:flutter/material.dart';

import '../../core/theme/admin_theme.dart';
import 'admin_page_header.dart';

/// Standard workspace for search, filters, results and pagination.
class AdminListWorkspace extends StatelessWidget {
  const AdminListWorkspace({
    required this.title,
    this.filters,
    required this.child,
    this.onRefresh,
    this.trailing,
    super.key,
  });

  final String title;
  final Widget? filters;
  final Widget child;
  final VoidCallback? onRefresh;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              if (onRefresh != null)
                IconButton.outlined(
                  tooltip: 'Actualizar',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                ),
              if (trailing != null) Flexible(child: trailing!),
            ],
          ),
          const SizedBox(height: AdminTheme.space20),
          if (filters != null) ...[
            filters!,
            const SizedBox(height: AdminTheme.space24),
          ],
          child,
        ],
      ),
    ),
  );
}

/// Common full-width list page. Features supply filters, results and actions.
class AdminListPage extends StatelessWidget {
  const AdminListPage({required this.title, required this.children, super.key});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final content = [...children];
    Widget? action;
    if (content.isNotEmpty && content.first is AdminPageHeader) {
      action = (content.removeAt(0) as AdminPageHeader).trailing;
      if (content.isNotEmpty && content.first is SizedBox) content.removeAt(0);
    }
    return ListView(
      padding: AdminTheme.pagePadding(context),
      children: [
        AdminListWorkspace(
          title: title,
          trailing: action,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: content,
          ),
        ),
      ],
    );
  }
}

/// An outlined, width-constrained filter that fits in a responsive Wrap.
class AdminFilterSelect<T> extends StatelessWidget {
  const AdminFilterSelect({
    required this.items,
    required this.onChanged,
    this.value,
    this.hint,
    super.key,
  });
  final T? value;
  final Widget? hint;
  final List<DropdownMenuItem<T?>> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 220),
    child: DropdownButtonFormField<T?>(
      initialValue: value,
      key: ValueKey(value),
      isExpanded: true,
      hint: hint,
      items: items,
      onChanged: onChanged,
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    ),
  );
}
