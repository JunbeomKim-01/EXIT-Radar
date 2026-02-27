import 'package:flutter/material.dart';

import '../../controllers/home_controller.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';

class RadarTab extends StatelessWidget {
  final HomeController controller;
  final Map<String, dynamic>? contextData;

  const RadarTab({super.key, required this.controller, this.contextData});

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

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final highlightSymbol = contextData?['symbol']?.toString();

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.loading && controller.data == null) return const Center(child: CircularProgressIndicator());
        if (controller.error != null && controller.data == null) return Center(child: Text('에러: ${controller.error}'));

        final list = controller.data?.topSurges ?? const [];
        if (list.isEmpty) {
          return Center(child: Text('아직 데이터가 없습니다.\n(워커가 시그널을 생성하면 표시돼요)', textAlign: TextAlign.center, style: TextStyle(fontSize: r.sp(12), color: Colors.black54)));
        }

        return ListView(
          padding: EdgeInsets.symmetric(horizontal: r.px, vertical: r.py),
          children: list.map((s) {
            final color = _bandColor(s.band);
            final tags = s.reasons.take(2).toList();
            final isHighlighted = highlightSymbol == s.ticker;
            return Padding(
              padding: EdgeInsets.only(bottom: r.gapS),
              child: Container(
                decoration: BoxDecoration(
                  color: iosCard,
                  borderRadius: BorderRadius.circular(r.radiusM),
                  border: Border.all(color: isHighlighted ? color.withOpacity(0.5) : Colors.black.withOpacity(0.05), width: isHighlighted ? 2 : 0.5),
                  boxShadow: isHighlighted ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: r.c(r.vs(0.06), 16, 26))] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: r.c(r.vs(0.03), 10, 14))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(r.radiusM),
                  child: Container(
                    decoration: BoxDecoration(border: Border(left: BorderSide(color: color, width: r.c(r.vs(0.012), 3, 5)))),
                    padding: EdgeInsets.all(r.c(r.vs(0.045), 14, 18)),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(width: r.c(r.vw(0.14), 54, 72), child: Text(s.ticker, style: TextStyle(fontSize: r.sp(18), fontWeight: FontWeight.w900))),
                                Text('—', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.bold, color: Colors.grey)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${s.score}', style: TextStyle(fontSize: r.sp(24), fontWeight: FontWeight.w900, color: color)),
                                Text('RISK SCORE', style: TextStyle(fontSize: r.sp(9), fontWeight: FontWeight.bold, color: Colors.grey)),
                              ],
                            )
                          ],
                        ),
                        SizedBox(height: r.gapS),
                        const Divider(height: 1, color: Colors.black12),
                        SizedBox(height: r.gapS),
                        Wrap(
                          spacing: r.c(r.vw(0.02), 8, 10),
                          runSpacing: r.c(r.vh(0.006), 4, 8),
                          children: tags.map((t) {
                            return Container(
                              padding: EdgeInsets.symmetric(horizontal: r.c(r.vs(0.03), 8, 10), vertical: r.c(r.vs(0.016), 4, 6)),
                              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(r.c(r.vs(0.02), 6, 8))),
                              child: Text(t, style: TextStyle(fontSize: r.sp(10), fontWeight: FontWeight.bold, color: color)),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
