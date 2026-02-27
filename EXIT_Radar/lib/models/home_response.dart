class HomeResponse {
  final String portfolioBand; // SAFE/WARN/DANGER
  final num portfolioRiskIndex;
  final List<TopSurge> topSurges;
  final List<BriefingItem> briefings;

  const HomeResponse({
    required this.portfolioBand,
    required this.portfolioRiskIndex,
    required this.topSurges,
    required this.briefings,
  });

  HomeResponse copyWith({
    String? portfolioBand,
    num? portfolioRiskIndex,
    List<TopSurge>? topSurges,
    List<BriefingItem>? briefings,
  }) {
    return HomeResponse(
      portfolioBand: portfolioBand ?? this.portfolioBand,
      portfolioRiskIndex: portfolioRiskIndex ?? this.portfolioRiskIndex,
      topSurges: topSurges ?? this.topSurges,
      briefings: briefings ?? this.briefings,
    );
  }
}

class TopSurge {
  final String ticker;
  final int score;
  final String band;
  final List<String> reasons;

  const TopSurge({
    required this.ticker,
    required this.score,
    required this.band,
    required this.reasons,
  });
}

class BriefingItem {
  final String type;   // e.g. INSIDER_SELL / VOLUME_SPIKE (future)
  final String ticker; // symbol
  final String title;
  final String subtitle;
  final DateTime createdAt;

  const BriefingItem({
    required this.type,
    required this.ticker,
    required this.title,
    required this.subtitle,
    required this.createdAt,
  });
}
