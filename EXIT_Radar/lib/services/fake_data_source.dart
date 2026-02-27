import '../models/home_response.dart';
import '../models/signal_item.dart';
import 'data_source.dart';

/// Fake datasource (no API calls)
class FakeRadarDataSource implements RadarDataSource {
  @override
  Future<HomeResponse> fetchHome() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    return HomeResponse(
      portfolioBand: 'DANGER',
      portfolioRiskIndex: 82.4,
      topSurges: const [
        TopSurge(
          ticker: 'NVDA',
          score: 94,
          band: 'DANGER',
          reasons: ['거래량 급증', '급락 감지', '분산(상승+매도압력)'],
        ),
        TopSurge(
          ticker: 'TSLA',
          score: 72,
          band: 'WARN',
          reasons: ['변동성 확대', '매도압력 증가'],
        ),
        TopSurge(
          ticker: 'AAPL',
          score: 28,
          band: 'SAFE',
          reasons: ['방어적 흐름', '안정 구간'],
        ),
      ],
      briefings: [
        BriefingItem(
          type: 'VOLUME_SPIKE',
          ticker: 'NVDA',
          title: 'NVDA 이상 거래 감지',
          subtitle: '평균 대비 거래량 600% 증가',
          createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
        ),
        BriefingItem(
          type: 'PRICE_DUMP',
          ticker: 'TLT',
          title: 'TLT 급락/매도 압력 감지',
          subtitle: '단기 변동성 급증',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
    );
  }

  @override
  Future<List<SignalItem>> fetchSignals({int limit = 50}) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final now = DateTime.now();
    final items = <SignalItem>[
      SignalItem(
        ticker: 'NVDA',
        type: 'VOLUME_SPIKE',
        scoreDelta: 24,
        reasons: const ['거래량 급증', '호가 잔량 불균형'],
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
      SignalItem(
        ticker: 'NVDA',
        type: 'PRICE_DUMP',
        scoreDelta: 18,
        reasons: const ['전일 대비 하락 폭 확대', '단기 매도세'],
        createdAt: now.subtract(const Duration(minutes: 35)),
      ),
      SignalItem(
        ticker: 'TLT',
        type: 'DISTRIBUTION',
        scoreDelta: 12,
        reasons: const ['옵션 미결제약정 증가', '헤지 수요 증가'],
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ];

    if (limit <= 0) return const [];
    return items.take(limit).toList(growable: false);
  }
}
