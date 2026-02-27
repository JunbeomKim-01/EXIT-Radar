import 'package:flutter/material.dart';

import '../../controllers/signals_controller.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../widgets/ios_card.dart';

class SignalsTab extends StatefulWidget {
  final SignalsController controller;
  final Map<String, dynamic>? contextData;

  const SignalsTab({super.key, required this.controller, this.contextData});

  @override
  State<SignalsTab> createState() => _SignalsTabState();
}

class _SignalsTabState extends State<SignalsTab> {
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _filter = (widget.contextData?['type']?.toString() ?? 'all');
  }

  @override
  void didUpdateWidget(covariant SignalsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.contextData?['type']?.toString();
    if (next != null && next != _filter) {
      setState(() {
        _filter = next;
      });
    }
  }

  bool _isVolumeType(String t) => t == 'VOLUME_SPIKE' || t == 'PRICE_DUMP' || t == 'DISTRIBUTION';
  Color _typeColor(String type) => _isVolumeType(type) ? iosOrange : iosRed;

  String _typeLabel(String type) {
    switch (type) {
      case 'VOLUME_SPIKE':
        return '거래량 급증';
      case 'PRICE_DUMP':
        return '급락 감지';
      case 'DISTRIBUTION':
        return '분산(상승+매도압력)';
      default:
        return type;
    }
  }

  String _timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return '방금 전';
    if (diff.inMinutes < 60) return '${diff.inMinutes}분 전';
    if (diff.inHours < 24) return '${diff.inHours}시간 전';
    return '${diff.inDays}일 전';
  }

  @override
  Widget build(BuildContext context) {
    final r = R(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (widget.controller.loading && widget.controller.items.isEmpty) return const Center(child: CircularProgressIndicator());
        if (widget.controller.error != null && widget.controller.items.isEmpty) return Center(child: Text('에러: ${widget.controller.error}'));

        final all = widget.controller.items;
        final filtered = all.where((s) {
          if (_filter == 'all') return true;
          if (_filter == 'volume') return _isVolumeType(s.type);
          return false;
        }).toList();

        return RefreshIndicator(
          onRefresh: () => widget.controller.refresh(limit: 100),
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: r.px, vertical: r.py),
            children: [
              _segmented(r),
              SizedBox(height: r.gapL),
              if (filtered.isEmpty)
                IosCard(
                  child: Text(
                    (_filter == 'insider' || _filter == 'institution')
                        ? '현재는 Fake Data 모드이며 이상거래 시그널만 표시합니다.\nAPI 완료 후 내부자/기관도 붙이면 됩니다.'
                        : '아직 시그널이 없습니다.\n(데이터가 생성되면 표시돼요)',
                    style: TextStyle(fontSize: r.sp(12), color: Colors.black54, height: 1.5),
                  ),
                )
              else
                Stack(
                  children: [
                    Positioned(left: r.c(r.vs(0.045), 16, 18), top: 0, bottom: 0, child: Container(width: r.c(r.vs(0.006), 1.5, 2.2), color: Colors.black.withOpacity(0.1))),
                    Column(
                      children: filtered.take(50).map((s) {
                        final color = _typeColor(s.type);
                        final title = '${s.ticker} · ${_typeLabel(s.type)} (＋${s.scoreDelta})';
                        final desc = s.reasons.isNotEmpty ? s.reasons.join(' · ') : 'Signal detected';
                        return Padding(
                          padding: EdgeInsets.only(bottom: r.gapM),
                          child: _feedItem(r, _typeLabel(s.type), _timeAgo(s.createdAt), title, desc, color),
                        );
                      }).toList(),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _segmented(R r) {
    return Container(
      padding: EdgeInsets.all(r.c(r.vs(0.012), 3.5, 5)),
      decoration: BoxDecoration(color: Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(r.c(r.vs(0.03), 10, 14))),
      child: Row(
        children: [
          _segment(r, '전체', 'all'),
          _segment(r, '내부자', 'insider'),
          _segment(r, '기관', 'institution'),
          _segment(r, '이상거래', 'volume'),
        ],
      ),
    );
  }

  Widget _segment(R r, String label, String value) {
    final isActive = _filter == value;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _filter = value),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: r.c(r.vs(0.022), 7, 10)),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(r.c(r.vs(0.02), 7, 10)),
            boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: r.c(r.vs(0.015), 3, 5))] : [],
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.bold, color: isActive ? Colors.black87 : Colors.grey)),
        ),
      ),
    );
  }

  Widget _feedItem(R r, String tag, String time, String title, String desc, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: r.c(r.vs(0.04), 12, 16), left: r.c(r.vs(0.03), 10, 12)),
          width: r.c(r.vs(0.04), 12, 14),
          height: r.c(r.vs(0.04), 12, 14),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: r.c(r.vs(0.008), 2.5, 3.2))),
        ),
        SizedBox(width: r.c(r.vw(0.04), 12, 18)),
        Expanded(
          child: IosCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: r.c(r.vs(0.03), 8, 10), vertical: r.c(r.vs(0.016), 4, 6)),
                      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(r.c(r.vs(0.02), 6, 8))),
                      child: Text(tag, style: TextStyle(fontSize: r.sp(10), fontWeight: FontWeight.bold, color: color)),
                    ),
                    Text(time, style: TextStyle(fontSize: r.sp(10), fontWeight: FontWeight.bold, color: Colors.grey)),
                  ],
                ),
                SizedBox(height: r.gapS),
                Text(title, style: TextStyle(fontSize: r.sp(14), fontWeight: FontWeight.bold, color: Colors.black87)),
                SizedBox(height: r.c(r.vh(0.006), 4, 8)),
                Text(desc, style: TextStyle(fontSize: r.sp(11), color: Colors.black54, height: 1.5)),
              ],
            ),
          ),
        )
      ],
    );
  }
}
