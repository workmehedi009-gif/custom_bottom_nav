import 'package:flutter/material.dart';
import '../data.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../di/locator.dart';
import '../widgets/common.dart';

class Epics extends StatelessWidget {
  final bool wide;
  const Epics({super.key, required this.wide});
  @override
  Widget build(BuildContext context) => Obx(() {
    final s = getIt<AppController>(), p = Pal.of(context);
    final sel = epicOf(s.selectedEpic.value);
    final totalPts = 159, donePct = 35;

    final map = Glass(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Heading('Star map', sub: 'Planet size is scope · lit moons are finished issues · pick a planet'),
      SizedBox(height: wide ? 480 : 380, child: LayoutBuilder(builder: (_, c) => Stack(children: [
        for (final e in epics)
          Positioned(
            left: e.pos.dx * c.maxWidth - e.size * 1.2,
            top: e.pos.dy * c.maxHeight - e.size * 1.2 - 8,
            child: GestureDetector(
              onTap: () => s.selectEpic(e.id),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Planet(color: e.color, size: e.size, ring: e.id == 'sync', selected: e.id == sel.id, moons: 5, lit: s.doneInEpic(e.id).clamp(0, 5)),
                Transform.translate(offset: Offset(0, -e.size * .9), child: Text(e.name, style: TextStyle(color: p.text, fontSize: 11, fontWeight: FontWeight.w600))),
              ]),
            ),
          ),
      ]))),
    ]));

    final epicIssues = s.ofEpic(sel.id);
    final done = epicIssues.where((i) => i.status == Status.done).length;
    final open = epicIssues.where((i) => i.status != Status.done).toList();
    final pct = epicIssues.isEmpty ? 0.0 : done / epicIssues.length;

    final detail = Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color.lerp(sel.color, Colors.white, .5)!, sel.color]))),
        const SizedBox(width: 12),
        Expanded(child: Text(sel.name, style: TextStyle(color: p.text, fontSize: 22, fontWeight: FontWeight.w800))),
      ]),
      const SizedBox(height: 8),
      Text(sel.blurb, style: TextStyle(color: p.sub, fontSize: 13)),
      const SizedBox(height: 14),
      Row(children: [
        Ring(value: pct, size: 100, color: sel.color, child: Text('${(pct * 100).round()}%', style: TextStyle(color: p.text, fontSize: 20, fontWeight: FontWeight.w800))),
        const SizedBox(width: 16),
        Expanded(child: Column(children: [
          _kv(p, 'Lead', sel.lead), _kv(p, 'Ships in', sel.ships), _kv(p, 'In this sprint', '${epicIssues.length} issues'),
        ])),
      ]),
      const SizedBox(height: 14),
      Text('Open issues  ${open.length}', style: TextStyle(color: p.text, fontWeight: FontWeight.w700, fontSize: 13)),
      const SizedBox(height: 6),
      for (final i in open) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(i.title, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.text, fontSize: 13, fontWeight: FontWeight.w600)),
          Text('${i.id} · ${i.status.label}', style: TextStyle(color: p.sub, fontSize: 10)),
        ])),
        Avatar(i.who, size: 22),
      ])),
    ]));

    return ListView(padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 8, wide ? 28 : 16, 32), children: [
      Text('Epics', style: TextStyle(fontSize: wide ? 40 : 28, fontWeight: FontWeight.w800, color: p.text, letterSpacing: -1)),
      Text('${epics.length} epics in flight · $donePct% of $totalPts points done · two ship in 4.2 on Nov 13, 2026', style: TextStyle(color: p.sub, fontSize: 13)),
      const SizedBox(height: 18),
      if (wide) Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 5, child: map), const SizedBox(width: 18), Expanded(flex: 3, child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: KeyedSubtree(key: ValueKey(sel.id), child: detail)))])
      else ...[map, const SizedBox(height: 14), AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: KeyedSubtree(key: ValueKey(sel.id), child: detail))],
    ]);
  });

  Widget _kv(Pal p, String k, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
        Text(k, style: TextStyle(color: p.sub, fontSize: 12)), const SizedBox(width: 8), Expanded(child: Text(v, textAlign: TextAlign.end, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.text, fontSize: 12, fontWeight: FontWeight.w700)))]));
}
