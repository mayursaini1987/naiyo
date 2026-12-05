/// Outcome produced when spinning the Naiyo grooming perks wheel.
class SpinOutcome {
  const SpinOutcome({
    required this.segmentIndex,
    required this.prizeLabel,
    required this.coinsWon,
    required this.remainingSpins,
  });

  final int segmentIndex;
  final String prizeLabel;
  final int coinsWon;
  final int remainingSpins;
}
