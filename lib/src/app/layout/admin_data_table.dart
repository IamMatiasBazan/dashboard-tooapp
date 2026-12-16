import 'package:material_ui/material_ui.dart';

import '../../core/theme/admin_theme.dart';
import 'admin_list_workspace.dart';

/// Responsive administrative data list: a full-width table or labelled records.
class AdminDataTable extends StatelessWidget {
  const AdminDataTable({
    required this.columns,
    required this.rows,
    this.compactRowBuilder,
    super.key,
  });

  final List<DataColumn> columns;
  final List<DataRow> rows;
  final Widget Function(BuildContext context, int index, DataRow row)?
  compactRowBuilder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stacked = constraints.maxWidth < 1120 || columns.length > 6;
      final availableHeight = AdminListResultsExtent.maybeOf(context);
      final tableMinHeight = !stacked && availableHeight != null
          ? (availableHeight - AdminTheme.listPaginationReserveHeight)
                .clamp(0.0, double.infinity)
                .toDouble()
          : null;
      if (stacked) {
        return Column(
          children: [
            for (var index = 0; index < rows.length; index++)
              compactRowBuilder?.call(context, index, rows[index]) ??
                  _RecordCard(columns: columns, row: rows[index]),
          ],
        );
      }
      return Container(
        width: double.infinity,
        constraints: tableMinHeight == null
            ? null
            : BoxConstraints(minHeight: tableMinHeight),
        decoration: BoxDecoration(
          color: AdminTheme.surface,
          borderRadius: BorderRadius.circular(AdminTheme.cornerCard),
          border: Border.all(color: AdminTheme.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AdminTheme.cornerCard),
          child: DataTable(
            showCheckboxColumn: false,
            horizontalMargin: 20,
            headingRowHeight: AdminTheme.tableHeadingHeight,
            dataRowMinHeight: AdminTheme.tableRowHeight,
            dataRowMaxHeight: AdminTheme.tableRowHeight,
            dataRowColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.hovered)
                  ? AdminTheme.brandSoft
                  : null,
            ),
            columnSpacing: 20,
            headingRowColor: const WidgetStatePropertyAll(
              AdminTheme.tableHeader,
            ),
            headingTextStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AdminTheme.brand,
              fontWeight: FontWeight.w600,
            ),
            dataTextStyle: Theme.of(context).textTheme.bodyMedium,
            dividerThickness: 1,
            columns: columns,
            rows: rows,
          ),
        ),
      );
    },
  );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.columns, required this.row});

  final List<DataColumn> columns;
  final DataRow row;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(AdminTheme.cornerCard),
        border: Border.all(color: AdminTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < columns.length; index++) ...[
            if (index > 0) const Divider(height: 18, color: AdminTheme.border),
            _RecordField(
              label: columns[index].label,
              cell: row.cells[index],
              numeric: columns[index].numeric,
            ),
          ],
        ],
      ),
    );
    if (row.onSelectChanged == null) return content;
    return Semantics(
      button: true,
      selected: row.selected,
      child: InkWell(
        onTap: () => row.onSelectChanged?.call(!row.selected),
        borderRadius: BorderRadius.circular(AdminTheme.cornerCard),
        child: content,
      ),
    );
  }
}

class _RecordField extends StatelessWidget {
  const _RecordField({
    required this.label,
    required this.cell,
    required this.numeric,
  });

  final Widget label;
  final DataCell cell;
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: AdminTheme.textMuted, fontWeight: FontWeight.w600);
    final value = cell.showEditIcon
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              cell.child,
              const SizedBox(width: 8),
              const Icon(Icons.edit, size: 16),
            ],
          )
        : cell.child;
    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTextStyle(style: labelStyle ?? const TextStyle(), child: label),
        const SizedBox(height: 4),
        Align(
          alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
          child: value,
        ),
      ],
    );
    if (cell.onTap == null && cell.onLongPress == null) return field;
    return InkWell(
      onTap: cell.onTap,
      onLongPress: cell.onLongPress,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: field,
      ),
    );
  }
}

class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge({
    required this.label,
    this.positive = false,
    super.key,
  });

  final String label;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final color = positive ? AdminTheme.success : AdminTheme.textMuted;
    final background = positive
        ? AdminTheme.successSoft
        : AdminTheme.tableHeader;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
