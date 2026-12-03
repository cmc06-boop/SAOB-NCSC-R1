import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../data/models.dart';
import 'app_icon.dart';
import 'theme.dart';

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.accent = true,
    this.besideSubtitle,
    this.expand = false,
  });
  final String title, subtitle;
  final List<Widget> children;
  final bool accent;
  final Widget? besideSubtitle;
  final bool expand;
  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (accent) ...[
          const SizedBox(height: 6),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: red,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
        ] else
          const SizedBox(height: 0),
        if (besideSubtitle == null)
          Text(subtitle, style: const TextStyle(color: muted, height: 1.35))
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  subtitle,
                  style: const TextStyle(color: muted, height: 1.35),
                ),
              ),
              const SizedBox(width: 16),
              besideSubtitle!,
            ],
          ),
        SizedBox(height: besideSubtitle == null ? 22 : 14),
        ...children,
      ],
    );
    if (expand) {
      return Padding(padding: const EdgeInsets.all(26), child: column);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(26),
      child: column,
    );
  }
}

/// Compact table action: outlined at rest, filled and scaled on hover.
class HoverTableAction extends StatefulWidget {
  const HoverTableAction({
    super.key,
    required this.actionKey,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.disabledTooltip = 'Past years are view-only.',
  });

  final Key actionKey;
  final String label, icon, disabledTooltip;
  final Color color;
  final VoidCallback? onTap;

  @override
  State<HoverTableAction> createState() => _HoverTableActionState();
}

class _HoverTableActionState extends State<HoverTableAction> {
  bool _hovered = false;

  @override
  void didUpdateWidget(covariant HoverTableAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null) _hovered = false;
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.onTap != null;
    final filled = active && _hovered;
    final accent = active ? widget.color : const Color(0xffa0a8b5);
    return Tooltip(
      message: active ? widget.label : widget.disabledTooltip,
      child: MouseRegion(
        cursor: active ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) {
          if (active) setState(() => _hovered = true);
        },
        onExit: (_) {
          if (_hovered) setState(() => _hovered = false);
        },
        child: AnimatedScale(
          scale: filled ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: Material(
            color: filled ? accent : Colors.white,
            animationDuration: const Duration(milliseconds: 140),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: BorderSide(color: accent),
            ),
            child: InkWell(
              key: widget.actionKey,
              onTap: widget.onTap,
              hoverColor: Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 36,
                height: 32,
                child: Center(
                  child: AppIcon(widget.icon, size: 18,
                    color: filled ? Colors.white : accent,
                    semanticLabel: widget.label,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paint-only scale keeps nearby controls in place while a mouse hovers.
class HoverScaleButton extends StatefulWidget {
  const HoverScaleButton({super.key, required this.child, this.enabled = true});
  final Widget child;
  final bool enabled;

  @override
  State<HoverScaleButton> createState() => _HoverScaleButtonState();
}

class _HoverScaleButtonState extends State<HoverScaleButton> {
  bool _hovered = false;

  @override
  void didUpdateWidget(covariant HoverScaleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _hovered = false;
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) {
      if (widget.enabled) setState(() => _hovered = true);
    },
    onExit: (_) {
      if (_hovered) setState(() => _hovered = false);
    },
    child: AnimatedScale(
      scale: widget.enabled && _hovered ? 1.04 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: widget.child,
    ),
  );
}

// Match the Cancel action in the compact logout/delete confirmations.
ButtonStyle dialogCancelStyle() => TextButton.styleFrom(
  backgroundColor: const Color(0xffe9e9eb),
  foregroundColor: ink,
  minimumSize: const Size(88, 40),
  maximumSize: const Size(double.infinity, 40),
  visualDensity: VisualDensity.standard,
  padding: const EdgeInsets.symmetric(horizontal: 16),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
).copyWith(overlayColor: buttonInteraction(navy));

/// Match the visible height and typography of the dialog Cancel button.
ButtonStyle dialogPrimaryStyle({Color? backgroundColor, Color? foregroundColor}) =>
    FilledButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      minimumSize: const Size(88, 40),
      maximumSize: const Size(double.infinity, 40),
      visualDensity: VisualDensity.standard,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = 20});
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: line),
      boxShadow: cardShadow,
    ),
    child: Material(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      child: child,
    ),
  );
}

class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.width = 180,
    this.dense = false,
    this.boxKey,
    this.fieldHeight,
    this.labelStyle,
    this.matchFilterStyle = false,
    this.arrowRightPadding = 8,
    this.arrowShiftRight = 0,
  });
  final String label;
  final T value;
  final List<(T, String)> items;
  final ValueChanged<T>? onChanged;
  final double width;
  final bool dense;
  final Key? boxKey;
  final double? fieldHeight;
  final TextStyle? labelStyle;
  final bool matchFilterStyle;
  final double arrowRightPadding;
  final double arrowShiftRight;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label, style: labelStyle ?? (matchFilterStyle ? const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ink) : null)),
        SizedBox(height: dense ? 4 : 7),
        SizedBox(
          height: fieldHeight,
          child: AppDropdown<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          dense: dense,
          decoratorKey: boxKey,
          arrowRightPadding: arrowRightPadding,
          arrowShiftRight: arrowShiftRight,
          fieldTextStyle: TextStyle(
            fontFamily: 'Segoe UI',
            fontSize: fieldHeight != null ? 14 : 13,
            height: fieldHeight != null ? 1.2 : null,
            fontWeight: matchFilterStyle ? FontWeight.w700 : null,
            color: ink,
          ),
          decoration: InputDecoration(
            constraints: fieldHeight == null ? null : BoxConstraints.tightFor(height: fieldHeight),
            isDense: dense,
            filled: matchFilterStyle ? true : null,
            fillColor: matchFilterStyle ? Colors.white : null,
            contentPadding: matchFilterStyle ? const EdgeInsets.fromLTRB(12, 10, 0, 10) : EdgeInsets.symmetric(
              horizontal: 12,
              vertical: fieldHeight != null ? 0 : (dense ? 12 : 3),
            ),
          ),
          ),
        ),
      ],
    ),
  );
}

/// A compact, anchored select field: options open below the field rather
/// than covering the selected value. Used by filters and record editors.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.decoration,
    this.decoratorKey,
    this.dense = true,
    this.arrowRightPadding = 8,
    this.arrowShiftRight = 0,
    this.fieldTextStyle = const TextStyle(
      fontFamily: 'Segoe UI',
      fontSize: 13,
      color: ink,
    ),
  });

  final T value;
  final List<(T, String)> items;
  final ValueChanged<T>? onChanged;
  final InputDecoration decoration;
  final Key? decoratorKey;
  final bool dense;
  final double arrowRightPadding;
  final double arrowShiftRight;
  final TextStyle fieldTextStyle;

  @override
  Widget build(BuildContext context) {
    var selectedLabel = '';
    var longestLabel = 0;
    for (final option in items) {
      if (option.$1 == value) selectedLabel = option.$2;
      longestLabel = math.max(longestLabel, option.$2.length);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final fieldWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 180.0;
        // Wider menus let long UACS names wrap instead of being cut off.
        final menuWidth = math.max(
          fieldWidth,
          math.min(380.0, longestLabel * 6.5 + 48.0),
        );
        final menuHeight = math.min(
          320.0,
          MediaQuery.sizeOf(context).height * 0.6,
        );

        return PopupMenuButton<T>(
          enabled: onChanged != null && items.isNotEmpty,
          tooltip: 'Choose an option',
          position: PopupMenuPosition.under,
          offset: const Offset(0, 5),
          color: Colors.white,
          elevation: 6,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            side: BorderSide(color: line),
          ),
          constraints: BoxConstraints(
            minWidth: fieldWidth,
            maxWidth: menuWidth,
            maxHeight: menuHeight,
          ),
          onSelected: onChanged,
          itemBuilder: (context) => [
            for (final option in items)
              PopupMenuItem<T>(
                value: option.$1,
                child: Tooltip(
                  message: option.$2,
                  child: Text(
                    option.$2,
                    softWrap: true,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 13,
                      height: 1.25,
                      color: ink,
                    ),
                  ),
                ),
              ),
          ],
          child: InputDecorator(
            key: decoratorKey,
            decoration: decoration,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: dense ? 24 : 44),
              child: Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: selectedLabel,
                      child: Text(
                        selectedLabel.isEmpty ? 'Select…' : selectedLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: fieldTextStyle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: EdgeInsets.only(right: arrowRightPadding),
                    child: Transform.translate(
                      offset: Offset(arrowShiftRight, 0),
                      child: const AppIcon(
                        'chevron-down',
                        size: 18,
                        color: muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key, this.style});
  final String label;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: muted,
    );
    if (!label.endsWith(' *')) return Text(label, style: textStyle);
    return Text.rich(
      TextSpan(
        style: textStyle,
        children: [
          TextSpan(text: label.substring(0, label.length - 1)),
          const TextSpan(
            text: '*',
            style: TextStyle(color: red, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.onChanged,
    this.hint = 'Search UACS Code or Expense…',
  });
  final ValueChanged<String> onChanged;
  final String hint;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    child: TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const AppIcon('search', size: 22),
      ),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.text, this.detail = ''});
  final String text, detail;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xffe8eef8),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const AppIcon(
              'folder-open',
              size: 30,
              color: blue,
            ),
          ),
          const SizedBox(height: 14),
          Text(text, style: Theme.of(context).textTheme.titleMedium),
          if (detail.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(detail, style: const TextStyle(color: muted)),
            ),
        ],
      ),
    ),
  );
}

Widget tableText(Object? value, {double width = 200}) => Tooltip(
  message: (value ?? '').toString(),
  child: ConstrainedBox(
    constraints: BoxConstraints(maxWidth: width),
    child: Text(
      (value ?? '').toString(),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
  ),
);

class WideTable extends StatefulWidget {
  const WideTable({
    super.key,
    required this.columns,
    required this.rows,
    this.numeric = const {},
    this.empty = 'No records found.',
    this.selected = const {},
    this.onSelect,
  });
  final List<String> columns;
  final List<List<Widget>> rows;
  final Set<int> numeric;
  final String empty;
  final Set<int> selected;
  final ValueChanged<int>? onSelect;
  @override
  State<WideTable> createState() => _WideTableState();
}

class _WideTableState extends State<WideTable> {
  final controller = ScrollController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.rows.isEmpty) return EmptyState(text: widget.empty);
    return LayoutBuilder(
      builder: (context, c) => Scrollbar(
        controller: controller,
        thumbVisibility: true,
        notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            controller: controller,
            primary: false,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: c.maxWidth),
              child: DataTable(
                showCheckboxColumn: false,
                columns: [
                  for (var i = 0; i < widget.columns.length; i++)
                    DataColumn(
                      label: Center(
                        child: Text(
                          widget.columns[i],
                          textAlign: TextAlign.center,
                        ),
                      ),
                      numeric: widget.numeric.contains(i),
                    ),
                ],
                rows: [
                  for (var i = 0; i < widget.rows.length; i++)
                    DataRow(
                      selected: widget.selected.contains(i),
                      onSelectChanged: widget.onSelect == null
                          ? null
                          : (_) => widget.onSelect!(i),
                      cells: widget.rows[i].map(DataCell.new).toList(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BudgetTable extends StatefulWidget {
  const BudgetTable({
    super.key,
    required this.records,
    this.startIndex = 0,
    this.selectedId,
    this.onSelect,
    this.total,
    this.totalLabel = '',
    this.showActions = false,
    this.actionsEnabled = false,
    this.onEdit,
    this.onDelete,
  });
  final List<BudgetRecord> records;
  final int startIndex;
  final int? selectedId;
  final ValueChanged<BudgetRecord>? onSelect;
  final Totals? total;
  final String totalLabel;
  final bool showActions, actionsEnabled;
  final ValueChanged<BudgetRecord>? onEdit, onDelete;
  @override
  State<BudgetTable> createState() => _BudgetTableState();
}

class _BudgetTableState extends State<BudgetTable> {
  final _scroll = ScrollController();
  final _horizontal = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  static const _border = BorderSide(color: Color(0xffc3d2e6));
  static const _pad = 24.0;

  double _textWidth(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  /// Grow each column to fit the widest header/body/total cell on this page.
  List<double> _measuredWidths(
    List<BudgetRecord> records,
    Totals? total,
    TextStyle measure,
  ) {
    final samples = <List<String>>[
      ['#', for (var i = 0; i < records.length; i++) '${widget.startIndex + i + 1}'],
      [
        'UACS Code',
        for (final r in records) displayCode(r.code),
      ],
      [
        'Expense (UACS Name)',
        for (final r in records) r.name,
        if (total != null) 'Program Total (${widget.totalLabel})',
      ],
      [
        'Allotment',
        for (final r in records) money(r.allotment),
        if (total != null) money(total.allotment),
      ],
      [
        'Obligation',
        for (final r in records) money(r.obligation),
        if (total != null) money(total.obligation),
      ],
      [
        'Obligation Rate',
        for (final r in records) rate(r.obligation, r.allotment),
        if (total != null) rate(total.obligation, total.allotment),
      ],
      [
        'Balance',
        for (final r in records) money(r.balance),
        if (total != null) money(total.balance),
      ],
      [
        'Disbursement',
        for (final r in records) money(r.disbursement),
        if (total != null) money(total.disbursement),
      ],
      [
        'Disbursement Rate',
        for (final r in records) rate(r.disbursement, r.obligation),
        if (total != null) rate(total.disbursement, total.obligation),
      ],
      [
        'Remarks',
        for (final r in records) r.remarks,
      ],
    ];
    const mins = [
      48.0,
      110.0,
      180.0,
      120.0,
      120.0,
      130.0,
      120.0,
      130.0,
      150.0,
      160.0,
    ];
    const caps = [
      56.0,
      160.0,
      420.0,
      280.0,
      280.0,
      170.0,
      280.0,
      280.0,
      180.0,
      360.0,
    ];
    return [
      for (var i = 0; i < samples.length; i++)
        () {
          var maxWidth = 0.0;
          for (final text in samples[i]) {
            if (text.isEmpty) continue;
            maxWidth = math.max(maxWidth, _textWidth(text, measure));
          }
          return math.max(mins[i], math.min(maxWidth + _pad, caps[i]));
        }(),
      if (widget.showActions) 112.0,
    ];
  }

  TableRow _row(List<Widget> cells, Color color, [VoidCallback? onTap]) =>
      TableRow(
        decoration: BoxDecoration(color: color),
        children: [
          for (final cell in cells)
            TableCell(
              verticalAlignment: TableCellVerticalAlignment.middle,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: cell,
              ),
            ),
        ],
      );

  Widget _recordActions(BudgetRecord record) {
    final enabled = widget.actionsEnabled &&
        record.id != null && record.year == manilaNow().year;
    Widget action(String label, String icon, Color color,
        ValueChanged<BudgetRecord>? callback) {
      final active = enabled && callback != null;
      return HoverTableAction(
        actionKey: ValueKey('budget-${label.toLowerCase()}-${record.id}'),
        label: label,
        icon: icon,
        color: color,
        onTap: active ? () => callback(record) : null,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          action('Edit', 'pencil', blue, widget.onEdit),
          const SizedBox(width: 8),
          action('Delete', 'trash-2', red, widget.onDelete),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final records = widget.records;
    final total = widget.total;
    const header = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: navy,
    );
    const body = TextStyle(fontSize: 13, color: ink);
    const amount = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: ink,
    );
    const totalStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w800,
      color: navy,
    );
    final measured = _measuredWidths(records, total, totalStyle);
    final contentWidth = measured.fold<double>(0, (sum, width) => sum + width);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.max(constraints.maxWidth, contentWidth);
        final widths = List<double>.from(measured);
        if (width > contentWidth + 1) {
          final extra = width - contentWidth;
          widths[2] += extra * 0.6;
          widths[9] += extra * 0.4;
        }
        final columns = <int, TableColumnWidth>{
          for (var i = 0; i < widths.length; i++) i: FixedColumnWidth(widths[i]),
        };
        final headerTable = Table(
          border: const TableBorder(verticalInside: _border, bottom: _border),
          columnWidths: columns,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            _row([
              _BudgetCell('#', align: TextAlign.center, style: header),
              _BudgetCell('UACS Code', align: TextAlign.center, style: header),
              _BudgetCell('Expense (UACS Name)', align: TextAlign.center, style: header),
              _BudgetCell('Allotment', align: TextAlign.center, style: header),
              _BudgetCell('Obligation', align: TextAlign.center, style: header),
              _BudgetCell(
                'Obligation Rate',
                align: TextAlign.center,
                style: header,
              ),
              _BudgetCell('Balance', align: TextAlign.center, style: header),
              _BudgetCell(
                'Disbursement',
                align: TextAlign.center,
                style: header,
              ),
              _BudgetCell(
                'Disbursement Rate',
                align: TextAlign.center,
                style: header,
              ),
              _BudgetCell('Remarks', align: TextAlign.center, style: header),
              if (widget.showActions)
                _BudgetCell('Actions', align: TextAlign.center, style: header),
            ], const Color(0xffcdddf4)),
          ],
        );
        final bodyTable = records.isEmpty ? null : Table(
          border: const TableBorder(
            horizontalInside: _border,
            verticalInside: _border,
          ),
          columnWidths: columns,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            for (final (i, r) in records.indexed)
              _row(
                [
                  _BudgetCell(
                    '${widget.startIndex + i + 1}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: blue,
                    ),
                  ),
                  _BudgetCell(displayCode(r.code), style: body, tip: true),
                  _BudgetCell(r.name, style: body, tip: true),
                  _BudgetCell(
                    money(r.allotment),
                    align: TextAlign.right,
                    style: amount,
                  ),
                  _BudgetCell(
                    money(r.obligation),
                    align: TextAlign.right,
                    style: amount,
                  ),
                  _BudgetCell(
                    rate(r.obligation, r.allotment),
                    align: TextAlign.right,
                    style: body,
                  ),
                  _BudgetCell(
                    money(r.balance),
                    align: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: navy,
                    ),
                  ),
                  _BudgetCell(
                    money(r.disbursement),
                    align: TextAlign.right,
                    style: amount,
                  ),
                  _BudgetCell(
                    rate(r.disbursement, r.obligation),
                    align: TextAlign.right,
                    style: body,
                  ),
                  _BudgetCell(r.remarks, style: body, tip: true),
                  if (widget.showActions)
                    _recordActions(r),
                ],
                r.id == widget.selectedId
                    ? const Color(0xffd4e5ff)
                    : i.isOdd
                    ? const Color(0xfff8fafc)
                    : Colors.white,
                widget.onSelect == null ? null : () => widget.onSelect!(r),
              ),
          ],
        );
        final totalTable = total == null ? null : Table(
          border: const TableBorder(verticalInside: _border, top: _border),
          columnWidths: columns,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            _row([
                const _BudgetCell(''),
                const _BudgetCell(''),
                _BudgetCell(
                  'Program Total (${widget.totalLabel})',
                  style: totalStyle,
                  tip: true,
                ),
                _BudgetCell(
                  money(total.allotment),
                  align: TextAlign.right,
                  style: totalStyle,
                ),
                _BudgetCell(
                  money(total.obligation),
                  align: TextAlign.right,
                  style: totalStyle,
                ),
                _BudgetCell(
                  rate(total.obligation, total.allotment),
                  align: TextAlign.right,
                  style: totalStyle,
                ),
                _BudgetCell(
                  money(total.balance),
                  align: TextAlign.right,
                  style: totalStyle,
                ),
                _BudgetCell(
                  money(total.disbursement),
                  align: TextAlign.right,
                  style: totalStyle,
                ),
                _BudgetCell(
                  rate(total.disbursement, total.obligation),
                  align: TextAlign.right,
                  style: totalStyle,
                ),
                const _BudgetCell(''),
                if (widget.showActions) const _BudgetCell(''),
              ], const Color(0xffdce8fa)),
          ],
        );
        if (bodyTable == null) {
          return const SizedBox(height: 120, child: Center(child: Text('No records found.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: muted),
          )));
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Scrollbar(
          controller: _scroll,
          thumbVisibility: false,
          notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
          child: Scrollbar(
            controller: _horizontal,
            thumbVisibility: width > constraints.maxWidth + 1,
            notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
            child: SingleChildScrollView(
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    headerTable,
                    Flexible(
                      child: SingleChildScrollView(
                        controller: _scroll,
                        child: bodyTable,
                      ),
                    ),
                    ?totalTable,
                  ],
                ),
              ),
            ),
          ),
          ),
        );
      },
    );
  }
}

class _BudgetCell extends StatelessWidget {
  const _BudgetCell(
    this.text, {
    this.align = TextAlign.left,
    this.style,
    this.tip = false,
  });
  final String text;
  final TextAlign align;
  final TextStyle? style;
  final bool tip;
  @override
  Widget build(BuildContext context) {
    final label = Text(text, textAlign: align, softWrap: true, style: style);
    return Padding(
      padding: EdgeInsets.only(
        left: align == TextAlign.left ? 12 : 8,
        right: align == TextAlign.right ? 12 : 8,
        top: 8,
        bottom: 8,
      ),
      child: tip && text.isNotEmpty
          ? Tooltip(message: text, child: label)
          : label,
    );
  }
}

class Pager extends StatelessWidget {
  const Pager({
    super.key,
    required this.page,
    required this.count,
    required this.pageSize,
    required this.onChanged,
  });
  final int page, count, pageSize;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) {
    final maxPage = math.max(1, (count / pageSize).ceil());
    final p = page.clamp(1, maxPage),
        first = count == 0 ? 0 : (p - 1) * pageSize + 1;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Showing $first–${math.min(p * pageSize, count)} of $count',
              style: const TextStyle(fontSize: 12, color: muted),
            ),
          ),
          IconButton(
            tooltip: 'Previous page',
            onPressed: p > 1 ? () => onChanged(p - 1) : null,
            icon: const AppIcon('chevron-left'),
          ),
          Text('$p / $maxPage'),
          IconButton(
            tooltip: 'Next page',
            onPressed: p < maxPage ? () => onChanged(p + 1) : null,
            icon: const AppIcon('chevron-right'),
          ),
        ],
      ),
    );
  }
}

void showMessage(BuildContext context, String message, {bool error = false}) {
  const padding = EdgeInsets.symmetric(horizontal: 18, vertical: 14);
  final noticeColor = error ? red : navy;
  const messageStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: Colors.white,
  );
  final size = MediaQuery.sizeOf(context);
  final painter = TextPainter(
    text: TextSpan(text: message, style: messageStyle),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  // Position notices a little inward from the right and above the bottom.
  // Short messages get a comfortable minimum width; longer ones wrap.
  final rightInset = size.width >= 680 ? 48.0 : 20.0;
  final maxWidth = math.min(540.0, math.max(0.0, size.width - rightInset - 16));
  final contentWidth = painter.width + padding.horizontal;
  painter.dispose();
  final toastWidth = math.min(maxWidth, math.max(320.0, contentWidth));
  final left = math.max(16.0, size.width - toastWidth - rightInset);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: messageStyle),
      backgroundColor: noticeColor,
      behavior: SnackBarBehavior.floating,
      elevation: 8,
      padding: padding,
      margin: EdgeInsets.fromLTRB(left, 0, rightInset, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: noticeColor),
      ),
      duration: const Duration(seconds: 3),
    ),
  );
}

String friendlyError(Object error) => error is FinanceError
    ? error.message
    : 'The operation could not be completed. Close any other copy of the app and try again.';

/// Blur only the pixels underneath the rounded dialog surface.
class FrostedDialogSurface extends StatelessWidget {
  const FrostedDialogSurface({
    super.key,
    required this.child,
    this.radius = 18,
    this.tint = dialogGlass,
  });

  final Widget child;
  final double radius;
  final Color tint;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
      child: ColoredBox(color: tint, child: child),
    ),
  );
}

/// Keep Flutter's native AlertDialog layout and semantics, but frost its
/// material surface rather than blurring the full modal route.
class FrostedAlertDialog extends AlertDialog {
  const FrostedAlertDialog({
    super.key,
    super.backgroundColor,
    super.surfaceTintColor,
    super.titlePadding,
    super.title,
    super.contentPadding,
    super.content,
    super.actionsPadding,
    super.actionsAlignment,
    super.actions,
  });

  @override
  Widget build(BuildContext context) {
    final built = super.build(context);
    if (built is! Dialog) return built;
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: built.elevation,
      shadowColor: built.shadowColor,
      insetPadding: built.insetPadding,
      shape: built.shape,
      alignment: built.alignment,
      clipBehavior: built.clipBehavior,
      child: FrostedDialogSurface(
        child: built.child ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// Standard frosted dialog for custom forms and chart details.
Dialog frostedDialog({
  Key? key,
  AlignmentGeometry? alignment,
  EdgeInsets? insetPadding,
  required Widget child,
}) => Dialog(
  key: key,
  alignment: alignment,
  insetPadding: insetPadding,
  backgroundColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
  child: FrostedDialogSurface(child: child),
);

/// Show a modal with a dimmed, unblurred background.
Future<T?> showSoftDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showDialog<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  barrierColor: const Color(0x40000000),
  builder: builder,
);

Future<bool> confirm(
  BuildContext context,
  String title,
  String detail, {
  String confirmLabel = 'Confirm',
}) async =>
    await showSoftDialog<bool>(
      context: context,
      builder: (ctx) => title.trim().toLowerCase().startsWith('delete')
          ? CompactConfirmationDialog(
              dialogKey: const ValueKey('delete-dialog'),
              surfaceKey: const ValueKey('delete-surface'),
              closeKey: const ValueKey('confirm-close'),
              cancelKey: const ValueKey('confirm-cancel'),
              acceptKey: const ValueKey('confirm-accept'),
              title: title,
              detail: detail,
              confirmLabel: confirmLabel == 'Confirm' ? 'Delete' : confirmLabel,
              destructive: true,
            )
          : FrostedAlertDialog(
        backgroundColor: dialogGlass,
        surfaceTintColor: Colors.transparent,
        titlePadding: const EdgeInsets.fromLTRB(24, 16, 16, 8),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('confirm-close'),
              tooltip: 'Close confirmation',
              onPressed: () => Navigator.pop(ctx, false),
              icon: const AppIcon('x'),
            ),
          ],
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        content: SizedBox(
          width: 400,
          child: Text(
            detail,
            style: const TextStyle(fontSize: 14, color: ink),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          HoverScaleButton(
            enabled: true,
            child: TextButton(
              style: dialogCancelStyle(),
              key: const ValueKey('confirm-cancel'),
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
          ),
          HoverScaleButton(
            enabled: confirmLabel == 'Delete' || confirmLabel == 'Logout',
            child: FilledButton(
              key: const ValueKey('confirm-accept'),
              style: dialogPrimaryStyle(),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(confirmLabel),
            ),
          ),
        ],
      ),
    ) ??
    false;


/// Shared, centered confirmation surface for Logout and Delete.
class CompactConfirmationDialog extends StatelessWidget {
  const CompactConfirmationDialog({
    super.key,
    required this.dialogKey,
    required this.surfaceKey,
    required this.closeKey,
    required this.cancelKey,
    required this.acceptKey,
    required this.title,
    required this.detail,
    required this.confirmLabel,
    this.destructive = false,
  });

  final Key dialogKey, surfaceKey, closeKey, cancelKey, acceptKey;
  final String title, detail, confirmLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final accent = destructive ? const Color(0xffef252e) : navy;
    return Dialog(
      key: dialogKey,
      alignment: Alignment.center,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: const Color(0x30061c52),
      insetPadding: const EdgeInsets.all(20),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: FrostedDialogSurface(
        radius: 24,
        tint: Colors.transparent,
        child: Container(
        key: surfaceKey,
        width: 320,
        height: 238,
        decoration: const BoxDecoration(color: dialogGlass),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 21, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: destructive
                            ? const Color(0xffffe9e9)
                            : const Color(0xffe2eafa),
                      ),
                      child: Center(
                        child: destructive
                            ? Icon(Icons.info_outline, color: accent, size: 22)
                            : AppIcon('log-out', size: 20, color: accent),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          primary: false,
                          child: Text(
                            detail,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: HoverScaleButton(
                              enabled: true,
                              child: TextButton(
                                key: cancelKey,
                                onPressed: () => Navigator.pop(context, false),
                                style: dialogCancelStyle(),
                                child: const Text('Cancel',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: HoverScaleButton(
                              enabled: confirmLabel == 'Delete' || confirmLabel == 'Logout',
                              child: FilledButton(
                                key: acceptKey,
                                onPressed: () => Navigator.pop(context, true),
                                style: dialogPrimaryStyle(
                                  backgroundColor: accent,
                                  foregroundColor: Colors.white,
                                ),
                                child: Text(confirmLabel,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: IconButton(
                key: closeKey,
                tooltip: 'Close confirmation',
                onPressed: () => Navigator.pop(context, false),
                icon: const AppIcon('x', size: 17, color: muted),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
