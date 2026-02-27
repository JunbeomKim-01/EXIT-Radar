class SignalItem {
  final String ticker;
  final String type; // VOLUME_SPIKE / PRICE_DUMP / DISTRIBUTION ...
  final int scoreDelta;
  final List<String> reasons;
  final DateTime createdAt;

  const SignalItem({
    required this.ticker,
    required this.type,
    required this.scoreDelta,
    required this.reasons,
    required this.createdAt,
  });
}
