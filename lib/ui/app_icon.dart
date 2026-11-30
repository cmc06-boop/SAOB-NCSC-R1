import 'package:material_ui/material_ui.dart';

/// Consistent Material icons without external SVG assets.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.name, {
    super.key,
    this.size = 18,
    this.color,
    this.semanticLabel,
  });

  final String name;
  final double size;
  final Color? color;
  final String? semanticLabel;

  IconData get _symbol => switch (name) {
    'layout-dashboard' => Icons.space_dashboard_outlined,
    'account-balance' => Icons.account_balance_outlined,
    'wallet' => Icons.account_balance_wallet_outlined,
    'payments' => Icons.payments_outlined,
    'savings' => Icons.savings_outlined,
    'receipt-long' => Icons.receipt_long_outlined,
    'file-text' => Icons.summarize_outlined,
    'fact-check' => Icons.fact_check_outlined,
    'history' => Icons.history_outlined,
    'layers-3' => Icons.account_tree_outlined,
    'book-open' => Icons.table_rows_outlined,
    'database' => Icons.storage_outlined,
    'clipboard-check' => Icons.receipt_long_outlined,
    'clipboard-list' => Icons.list_alt_outlined,
    'chart-no-axes-column-increasing' => Icons.bar_chart_outlined,
    'folder-open' => Icons.folder_open_outlined,
    'folder' => Icons.folder_outlined,
    'hourglass' => Icons.hourglass_empty_outlined,
    'eye' => Icons.visibility_outlined,
    'eye-off' => Icons.visibility_off_outlined,
    'log-in' => Icons.login_outlined,
    'log-out' => Icons.logout_outlined,
    'user-round' => Icons.person_outline,
    'plus' => Icons.add,
    'pencil' => Icons.edit_outlined,
    'trash-2' => Icons.delete_outline,
    'download' => Icons.file_download_outlined,
    'printer' => Icons.print_outlined,
    'upload' => Icons.file_upload_outlined,
    'search' => Icons.search,
    'chevron-down' => Icons.keyboard_arrow_down,
    'chevron-left' => Icons.chevron_left,
    'chevron-right' => Icons.chevron_right,
    'arrow-left' => Icons.arrow_back,
    'x' => Icons.close,
    'circle' => Icons.radio_button_unchecked,
    'circle-dot' => Icons.radio_button_checked,
    'file-check' => Icons.task_alt_outlined,
    'file-warning' => Icons.report_problem_outlined,
    'lock' => Icons.lock_outline,
    _ => Icons.circle_outlined,
  };

  @override
  Widget build(BuildContext context) => Icon(
    _symbol,
    size: size,
    color: color,
    semanticLabel: semanticLabel,
  );
}
