import 'package:flutter/material.dart';

import '../../core/theme/admin_theme.dart';
import 'admin_page_header.dart';

/// Standard workspace for search, filters, results and pagination.
class AdminListWorkspace extends StatelessWidget {
  const AdminListWorkspace({
    required this.title,
    this.search,
    this.filters,
    this.toolbarTrailing,
    required this.child,
    this.onRefresh,
    this.trailing,
    super.key,
  });

  final String title;
  final Widget? search;
  final Widget? filters;
  final Widget? toolbarTrailing;
  final Widget child;
  final VoidCallback? onRefresh;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final compact = viewport.width < 600;
    final padding = compact ? 16.0 : 24.0;
    final fillResults = viewport.width >= AdminTheme.desktopBreakpoint;
    final pageVerticalGutters =
        AdminTheme.pageVerticalPaddingTop + AdminTheme.pageVerticalPaddingBottom;
    final availableContentHeight = viewport.height -
        AdminTheme.desktopAppBarHeight -
        pageVerticalGutters -
        (padding * 2);
    final toolbar = search == null && filters == null && toolbarTrailing == null
        ? null
        : LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= AdminTheme.desktopBreakpoint) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (search != null)
                      SizedBox(
                        width: AdminTheme.listSearchMaxWidth,
                        child: search,
                      ),
                    if (search != null &&
                        (filters != null || toolbarTrailing != null))
                      const SizedBox(width: AdminTheme.space12),
                    if (filters != null) Expanded(child: filters!),
                    if (filters != null && toolbarTrailing != null)
                      const SizedBox(width: AdminTheme.space12),
                    if (filters == null && toolbarTrailing != null)
                      const Spacer(),
                    if (toolbarTrailing != null) toolbarTrailing!,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (search != null) search!,
                  if (search != null &&
                      (filters != null || toolbarTrailing != null))
                    const SizedBox(height: AdminTheme.space12),
                  if (filters != null || toolbarTrailing != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (filters != null) Expanded(child: filters!),
                        if (filters != null && toolbarTrailing != null)
                          const SizedBox(width: AdminTheme.space12),
                        if (toolbarTrailing != null) toolbarTrailing!,
                      ],
                    ),
                ],
              );
            },
          );
    final content = Column(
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
        if (toolbar != null) ...[
          toolbar,
          const SizedBox(height: AdminTheme.space24),
        ],
        if (fillResults && availableContentHeight > 0)
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => AdminListResultsExtent(
                height: constraints.maxHeight,
                child: SingleChildScrollView(child: child),
              ),
            ),
          )
        else
          child,
      ],
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: fillResults && availableContentHeight > 0
            ? SizedBox(height: availableContentHeight, child: content)
            : content,
      ),
    );
  }
}

class AdminListResultsExtent extends InheritedWidget {
  const AdminListResultsExtent({
    required this.height,
    required super.child,
    super.key,
  });

  final double height;

  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdminListResultsExtent>()?.height;

  @override
  bool updateShouldNotify(AdminListResultsExtent oldWidget) =>
      height != oldWidget.height;
}

/// Common full-width list page. Features supply filters, results and actions.
class AdminListPage extends StatelessWidget {
  const AdminListPage({
    required this.title,
    required this.children,
    this.search,
    this.filters,
    this.toolbarTrailing,
    this.onRefresh,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final Widget? search;
  final Widget? filters;
  final Widget? toolbarTrailing;
  final VoidCallback? onRefresh;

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
          search: search,
          filters: filters,
          toolbarTrailing: toolbarTrailing ?? action,
          onRefresh: onRefresh,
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

class AdminCreateButton extends StatelessWidget {
  const AdminCreateButton({
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    icon: Icon(icon),
    label: Text(label),
  );
}
