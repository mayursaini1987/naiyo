/// Filterable grooming categories displayed on the Customer Home screen.
enum StudioCategory {
  all('All Studios'),
  haircutAndFade('Haircut & Fade'),
  beardRitual('Beard Ritual'),
  hotTowel('Hot Towel');

  const StudioCategory(this.label);

  final String label;
}
