import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../controllers/home_controller.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/signals_controller.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../services/repository.dart';
import 'tabs/home_tab.dart';
import 'tabs/radar_tab.dart';
import 'tabs/signals_tab.dart';
import 'tabs/alerts_tab.dart';
import 'tabs/portfolio_tab.dart';

class MainScreen extends StatefulWidget {
  final RadarRepository repository;
  const MainScreen({super.key, required this.repository});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final NavigationController nav;
  late final HomeController homeController;
  late final SignalsController signalsController;

  final List<Map<String, String>> tabInfo = const [
    {'title': '홈', 'sub': '요약 브리핑'},
    {'title': '레이더', 'sub': '종목 위험도 탐색'},
    {'title': '시그널', 'sub': '이벤트 근거 확인'},
    {'title': '알림 설정', 'sub': '룰 및 히스토리'},
    {'title': '포트폴리오', 'sub': '보유 자산 리스크'},
  ];

  @override
  void initState() {
    super.initState();
    nav = NavigationController();
    homeController = HomeController(widget.repository);
    signalsController = SignalsController(widget.repository);

    homeController.load();
    signalsController.load();
  }

  @override
  void dispose() {
    nav.dispose();
    homeController.dispose();
    signalsController.dispose();
    super.dispose();
  }

  void _toast(BuildContext context, String msg) {
    final r = R(context);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: TextStyle(fontWeight: FontWeight.bold, fontSize: r.sp(12))),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.c(r.vs(0.08), 22, 32))),
        margin: EdgeInsets.only(bottom: r.c(r.vh(0.03), 16, 26), left: r.px, right: r.px),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    final appBarH = r.c(r.vh(0.095), 64, 88);
    final iconBtn = r.c(r.vs(0.10), 34, 42);
    final bellSize = r.c(r.vs(0.055), 18, 22);
    final dot = r.c(r.vs(0.022), 7, 9);
    final dotPos = r.c(r.vs(0.018), 5, 7);

    return AnimatedBuilder(
      animation: nav,
      builder: (context, _) {
        final currentIndex = nav.index;

        return Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(appBarH),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: r.px, vertical: r.c(r.vh(0.012), 8, 14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tabInfo[currentIndex]['title']!,
                          style: TextStyle(fontSize: r.sp(28), fontWeight: FontWeight.w900, color: textMain, letterSpacing: -1),
                        ),
                        Text(
                          tabInfo[currentIndex]['sub']!.toUpperCase(),
                          style: TextStyle(fontSize: r.sp(11), fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5),
                        ),
                      ],
                    ),
                    Container(
                      width: iconBtn,
                      height: iconBtn,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black.withOpacity(0.05)),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: r.c(r.vs(0.01), 2, 6))],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(CupertinoIcons.bell, size: bellSize, color: Colors.black87),
                          Positioned(
                            top: dotPos,
                            right: dotPos,
                            child: Container(
                              width: dot,
                              height: dot,
                              decoration: BoxDecoration(color: iosRed, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: r.c(r.vs(0.006), 1.2, 1.8))),
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: IndexedStack(
            index: currentIndex,
            children: [
              HomeTab(
                controller: homeController,
                onNavigate: (idx, ctx) {
                  nav.navigate(idx, ctx);
                  if (ctx != null) _toast(context, '필터가 적용되었습니다.');
                },
              ),
              RadarTab(controller: homeController, contextData: nav.tabContext),
              SignalsTab(controller: signalsController, contextData: nav.tabContext),
              AlertsTab(contextData: nav.tabContext),
              const PortfolioTab(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              border: Border(top: BorderSide(color: Colors.black.withOpacity(0.1), width: 0.5)),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(top: r.c(r.vh(0.01), 6, 10), bottom: r.c(r.vh(0.006), 3, 6)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navItem(r, currentIndex, 0, CupertinoIcons.home, '홈'),
                    _navItem(r, currentIndex, 1, CupertinoIcons.compass, '레이더'),
                    _navItem(r, currentIndex, 2, CupertinoIcons.bolt_horizontal, '시그널'),
                    _navItem(r, currentIndex, 3, CupertinoIcons.square_list, '알림'),
                    _navItem(r, currentIndex, 4, CupertinoIcons.chart_pie, '자산'),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(R r, int current, int index, IconData icon, String label) {
    final isActive = current == index;
    return GestureDetector(
      onTap: () => nav.navigate(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? iosBlue : textSub, size: r.c(r.vs(0.065), 22, 28)),
          SizedBox(height: r.c(r.vh(0.006), 3, 5)),
          Text(label, style: TextStyle(fontSize: r.sp(10), fontWeight: FontWeight.bold, color: isActive ? iosBlue : textSub)),
        ],
      ),
    );
  }
}
