/// Reporting window selectable on the Studio Insights screen.
enum InsightsPeriod {
  daily('Daily'),
  weekly('Weekly'),
  monthly('Monthly');

  const InsightsPeriod(this.label);

  final String label;
}
