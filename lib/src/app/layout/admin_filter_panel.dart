import 'package:material_ui/material_ui.dart';

class AdminFilterPanel extends StatelessWidget {
  const AdminFilterPanel({
    required this.title,
    required this.description,
    required this.child,
    super.key,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
