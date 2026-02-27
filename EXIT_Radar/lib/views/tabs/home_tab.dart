import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../../controllers/home_controller.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../widgets/ios_card.dart';

class HomeTab extends StatelessWidget {
  final HomeController controller;
  final void Function(int index, Map<String, dynamic>? ctx) onNavigate;

  const HomeTab({super.key, required this.controller, required this.onNavigate});

  Color _bandColor(String band) {
    switch (band) {
      case 'DANGER':
        return iosRed;
      case 'WARN':
        return iosOrange;
      default:
        return iosGreen;
    }
  }

  String _bandLabel(String band) {
    switch (band) {
      case 'DANGER':
        return '위험 (Danger)';
      case 'WARN':
        return '주의 (Warn)';
      default:
        return '안전 (Safe)';
    }
  }

  bool _isVolumeType(String type) => type == 'VOLUME_SPIKE' || type == 'PRICE_DUMP' || type == 'DISTRIBUTION';

  @override
  Widget build(BuildContext context) {
    final r = R(context);

    final portfolioPad = r.c(r.vs(0.06), 18, 26);
    final portfolioRadius = r.radiusL;
    final surgeCardW = r.c(r.vw(0.36), 132, 168);
    final surgeCardH = r.c(r.vh(0.12), 96, 120);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: r.px, vertical: r.py),
            children: [
              if (controller.loading && controller.data == null)
                const Padding(padding: EdgeInsets.only(top: 120), child: Center(child: CircularProgressIndicator()))
              else if (controller.error != null && controller.data == null)
                IosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('데이터를 불러오지 못했습니다', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(controller.error!, style: const TextStyle(color: Colors.black54)),
                      const SizedBox(height: 12),
                      const Text('지금은 Fake Data 모드입니다.'),
                    ],
                  ),
                )
              else ...[
                Builder(builder: (_) {
                  final data = controller.data!;
                  final bandColor = _bandColor(data.portfolioBand);
                  final riskIndex = data.portfolioRiskIndex.toStringAsFixed(1);

                  return GestureDetector(
                    onTap: () => onNavigate(4, null),
                    child: Container(
                      padding: EdgeInsets.all(portfolioPad),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF1C1C1E), Color(0xFF2C2C2E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(portfolioRadius),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: r.c(r.vs(0.07), 14, 26), offset: Offset(0, r.c(r.vs(0.03), 6, 12)))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('내 포트폴리오 상태', style: TextStyle(color: Colors.white60, fontSize: r.sp(11), fontWeight: FontWeight.bold, letterSpacing: 1)),
                                  SizedBox(height: r.c(r.vh(0.006), 3, 6)),
                                  Row(
                                    children: [
                                      Container(width: r.c(r.vs(0.03), 10, 12), height: r.c(r.vs(0.03), 10, 12), decoration: BoxDecoration(color: bandColor, shape: BoxShape.circle)),
                                      SizedBox(width: r.c(r.vs(0.02), 6, 10)),
                                      Text(_bandLabel(data.portfolioBand), style: TextStyle(color: Colors.white, fontSize: r.sp(26), fontWeight: FontWeight.w900)),
                                    ],
                                  )
                                ],
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: r.c(r.vs(0.035), 10, 14), vertical: r.c(r.vs(0.022), 6, 10)),
                                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(r.c(r.vs(0.035), 10, 14)), border: Border.all(color: Colors.white24)),
                                child: Column(
                                  children: [
                                    Text('RISK INDEX', style: TextStyle(color: Colors.white54, fontSize: r.sp(9), fontWeight: FontWeight.bold)),
                                    Text(riskIndex, style: TextStyle(color: Colors.white, fontSize: r.sp(20), fontWeight: FontWeight.w900)),
                                  ],
                                ),
                              )
                            ],
                          ),
                          SizedBox(height: r.gapL),
                          Text(
                            data.topSurges.isNotEmpty ? '가장 위험한 종목: ${data.topSurges.first.ticker} (${data.topSurges.first.score}점)' : '아직 위험 신호가 없습니다.',
                            style: TextStyle(color: Colors.white70, fontSize: r.sp(14), fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                SizedBox(height: r.gapL),
                _sectionHeader(r, '위험 급등 종목', actionText: '전체보기 ↗', onAction: () => onNavigate(1, {'sort': 'surge'})),
                Builder(builder: (_) {
                  final data = controller.data!;
                  if (data.topSurges.isEmpty) {
                    return IosCard(child: Text('아직 Top 종목이 없습니다.\n(워커가 시그널을 생성하면 표시돼요)', style: TextStyle(fontSize: r.sp(12), color: Colors.black54, height: 1.4)));
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: data.topSurges.take(10).map((s) {
                        final c = _bandColor(s.band);
                        final reason = s.reasons.isNotEmpty ? s.reasons.first : 'Risk signal';
                        return Padding(
                          padding: EdgeInsets.only(right: r.c(r.vw(0.03), 10, 14)),
                          child: _surgeCard(r, surgeCardW, surgeCardH, s.ticker, '${s.score}점', '리스크 상승', reason, c, () => onNavigate(1, {'symbol': s.ticker})),
                        );
                      }).toList(),
                    ),
                  );
                }),
                SizedBox(height: r.gapL),
                _sectionHeader(r, '오늘의 핵심 시그널'),
                Builder(builder: (_) {
                  final data = controller.data!;
                  if (data.briefings.isEmpty) {
                    return IosCard(child: Text('아직 브리핑이 없습니다.', style: TextStyle(fontSize: r.sp(12), color: Colors.black54)));
                  }
                  return Column(
                    children: data.briefings.take(5).map((b) {
                      final isVolume = _isVolumeType(b.type);
                      final color = isVolume ? iosOrange : iosRed;
                      return Padding(
                        padding: EdgeInsets.only(bottom: r.gapS),
                        child: IosCard(
                          onTap: () => onNavigate(2, {'type': isVolume ? 'volume' : 'insider'}),
                          padding: EdgeInsets.all(r.c(r.vs(0.035), 10, 14)),
                          child: Row(
                            children: [
                              Container(
                                width: r.c(r.vs(0.12), 36, 44),
                                height: r.c(r.vs(0.12), 36, 44),
                                decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
                                child: Icon(isVolume ? CupertinoIcons.graph_square : CupertinoIcons.person_badge_minus, color: color, size: r.c(r.vs(0.06), 18, 22)),
                              ),
                              SizedBox(width: r.c(r.vw(0.04), 12, 18)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(b.title, style: TextStyle(fontSize: r.sp(14), fontWeight: FontWeight.bold)),
                                    SizedBox(height: r.c(r.vh(0.003), 2, 4)),
                                    Text(b.subtitle, style: TextStyle(fontSize: r.sp(11), color: Colors.grey, fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
                SizedBox(height: r.c(r.vh(0.06), 28, 44)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeader(R r, String title, {String? actionText, VoidCallback? onAction}) {
    return Padding(
      padding: EdgeInsets.only(bottom: r.gapS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title, style: TextStyle(fontSize: r.sp(18), fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          if (actionText != null)
            GestureDetector(onTap: onAction, child: Text(actionText, style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.bold, color: iosBlue))),
        ],
      ),
    );
  }

  Widget _surgeCard(R r, double w, double h, String symbol, String score, String surgeText, String reason, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: w,
        height: h,
        padding: EdgeInsets.all(r.c(r.vs(0.04), 14, 18)),
        decoration: BoxDecoration(
          color: iosCard,
          borderRadius: BorderRadius.circular(r.radiusM),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: r.c(r.vs(0.03), 9, 12))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(symbol, style: TextStyle(fontSize: r.sp(16), fontWeight: FontWeight.w900)),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: r.c(r.vs(0.018), 5, 7), vertical: r.c(r.vs(0.01), 2, 4)),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r.c(r.vs(0.012), 4, 6))),
                  child: Text(score, style: TextStyle(color: Colors.white, fontSize: r.sp(10), fontWeight: FontWeight.bold)),
                )
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(surgeText, style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.bold, color: color)),
                SizedBox(height: r.c(r.vh(0.002), 2, 3)),
                Text(reason, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: r.sp(10), fontWeight: FontWeight.w500, color: Colors.grey)),
              ],
            )
          ],
        ),
      ),
    );
  }
}
