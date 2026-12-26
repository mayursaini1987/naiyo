/// Reporting window selectable on the Studio Insights screen.
enum InsightsPeriod {
  daily('Today'),
  weekly('This Week'),
  monthly('This Month');

  const InsightsPeriod(this.label);

  final String label;
}
