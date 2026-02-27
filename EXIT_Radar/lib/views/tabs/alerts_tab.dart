import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../widgets/ios_card.dart';

class AlertsTab extends StatelessWidget {
  final Map<String, dynamic>? contextData;
  const AlertsTab({super.key, this.contextData});

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final isHistoryFocused = contextData?['focus'] == 'history';

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: r.px, vertical: r.py),
      children: [
        Text('활성 알림 룰 (RULE BUILDER)', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
        SizedBox(height: r.gapS),
        IosCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _ruleRow(r, '클러스터 매도 (C-Level)', 'CEO와 CFO가 7일 내 동시 매도 시', true),
              const Divider(height: 1, color: Colors.black12),
              _ruleRow(r, '리스크 스코어 급등', '보유 종목 점수가 1일 내 20점 이상 상승 시', true),
            ],
          ),
        ),
        SizedBox(height: r.gapM),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: r.c(r.vs(0.05), 14, 18)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(r.c(r.vs(0.04), 14, 18)),
            border: Border.all(color: Colors.black.withOpacity(0.1), width: r.c(r.vs(0.008), 1.6, 2.2), strokeAlign: BorderSide.strokeAlignInside),
          ),
          alignment: Alignment.center,
          child: Text('+ 새 룰 만들기', style: TextStyle(fontSize: r.sp(14), fontWeight: FontWeight.bold, color: Colors.grey)),
        ),
        SizedBox(height: r.gapL),
        Text('최근 발동 내역', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
        SizedBox(height: r.gapS),
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          transform: isHistoryFocused ? Matrix4.diagonal3Values(1.02, 1.02, 1) : Matrix4.identity(),
          child: IosCard(
            color: isHistoryFocused ? iosBlue.withOpacity(0.05) : Colors.black.withOpacity(0.02),
            border: Border.all(color: isHistoryFocused ? iosBlue.withOpacity(0.5) : Colors.transparent),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('클러스터 매도 룰 발동', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: iosBlue)),
                    Text('오늘 10:30 AM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                  ],
                ),
                SizedBox(height: 8),
                Text('NVDA 시그널 발생', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                SizedBox(height: 4),
                Text('조건 만족: (샘플) VOLUME_SPIKE + PRICE_DUMP', style: TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _ruleRow(R r, String title, String desc, bool isOn) {
    return Padding(
      padding: EdgeInsets.all(r.c(r.vs(0.045), 14, 18)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: r.sp(14), fontWeight: FontWeight.bold, color: Colors.black87)),
                SizedBox(height: r.c(r.vh(0.004), 3, 6)),
                Text(desc, style: TextStyle(fontSize: r.sp(11), color: Colors.grey)),
              ],
            ),
          ),
          CupertinoSwitch(value: isOn, activeColor: iosGreen, onChanged: (v) {}),
        ],
      ),
    );
  }
}
