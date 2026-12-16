import 'package:material_ui/material_ui.dart';

import '../../../core/theme/admin_theme.dart';
import '../../memberships/presentation/trial_settings_section.dart';
import 'category_limit_settings_section.dart';

class GeneralSettingsPage extends StatelessWidget {
  const GeneralSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: AdminTheme.pagePadding(context),
    child: Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AdminTheme.surface,
            borderRadius: BorderRadius.circular(AdminTheme.cornerCard),
            border: Border.all(color: AdminTheme.border),
          ),
          child: const Padding(
            padding: EdgeInsets.all(AdminTheme.space24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TrialSettingsSection(),
                CategoryLimitSettingsSection(),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
