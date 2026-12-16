import 'package:material_ui/material_ui.dart';

/// A compact page heading that keeps the current section and primary action clear.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({
    required this.title,
    required this.description,
    required this.icon,
    this.section,
    this.trailing,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final String? section;
  final Widget? trailing;

  // Route identity is already presented by AdminScaffold's app bar.
  @override
  Widget build(BuildContext context) => trailing == null
      ? const SizedBox.shrink()
      : Align(alignment: Alignment.centerRight, child: trailing!);
}
