import 'package:flutter/material.dart';

import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../widgets/ios_card.dart';

class PortfolioTab extends StatelessWidget {
  const PortfolioTab({super.key});

  @override
  Widget build(BuildContext context) {
    final r = R(context);

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: r.px, vertical: r.py),
      children: [
        IosCard(
          padding: EdgeInsets.symmetric(vertical: r.c(r.vh(0.05), 26, 40)),
          child: Column(
            children: [
              Text('포트폴리오 가중 리스크', style: TextStyle(fontSize: r.sp(10), fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
              SizedBox(height: r.c(r.vh(0.01), 6, 10)),
              const Text('82.4', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: iosRed)),
              SizedBox(height: r.c(r.vh(0.01), 6, 10)),
              Container(
                padding: EdgeInsets.symmetric(horizontal: r.c(r.vs(0.04), 10, 14), vertical: r.c(r.vs(0.02), 5, 7)),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(r.c(r.vs(0.06), 18, 24))),
                child: Text('위험 단계 (리밸런싱 요망)', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.bold, color: Colors.black54)),
              )
            ],
          ),
        ),
      ],
    );
  }
}
