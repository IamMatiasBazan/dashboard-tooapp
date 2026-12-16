import 'package:material_ui/material_ui.dart';

import '../../core/theme/admin_theme.dart';

/// Places related form fields together and separates field groups consistently.
class AdminFormLayout extends StatelessWidget {
  const AdminFormLayout({
    super.key,
    required this.groups,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<List<Widget>> groups;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final visibleGroups = groups.where((group) => group.isNotEmpty).toList();
    final children = <Widget>[];

    for (var groupIndex = 0; groupIndex < visibleGroups.length; groupIndex++) {
      if (groupIndex > 0) {
        children.add(const SizedBox(height: AdminTheme.formGroupSpacing));
      }

      final fields = visibleGroups[groupIndex];
      for (var fieldIndex = 0; fieldIndex < fields.length; fieldIndex++) {
        if (fieldIndex > 0) {
          children.add(const SizedBox(height: AdminTheme.formFieldSpacing));
        }
        children.add(fields[fieldIndex]);
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
    );
  }
}
