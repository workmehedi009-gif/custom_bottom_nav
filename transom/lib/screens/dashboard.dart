import 'package:flutter/material.dart';
import '../data.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../di/locator.dart';
import '../widgets/common.dart';

class Dashboard extends StatelessWidget {
  final bool wide;
  const Dashboard({super.key, required this.wide});
  @override
  Widget build(BuildContext context) => Obx(() {
    final s = getIt<AppController>(), p = Pal.of(context);
    final hour = DateTime.now().hour;
    final greet = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening';
    final left = s.totalPts - s.donePts;

    final orbit = Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Heading('Epics in orbit', sub: 'Each moon is an issue in this sprint · lit when it\'s done',
          trailing: TextButton(onPressed: () => s.setTab(2), child: const Text('All epics'))),
      SizedBox(height: wide ? 340 : 280, child: LayoutBuilder(builder: (_, c) {
        final es = epics.take(4).toList();
        const pos = [Offset(.18, .22), Offset(.68, .2), Offset(.4, .62), Offset(.78, .75)];
        return Stack(children: [
          for (int i = 0; i < es.length; i++)
            Positioned(
              left: pos[i].dx * c.maxWidth - es[i].size * 1.2,
              top: pos[i].dy * c.maxHeight - es[i].size * 1.2,
              child: GestureDetector(onTap: () => s.openEpic(es[i].id),
                  child: Planet(color: es[i].color, size: es[i].size * .85, ring: es[i].id == 'sync', moons: 5, lit: s.doneInEpic(es[i].id).clamp(0, 5))),
            ),
        ]);
      })),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final e in epics.take(4))
          _chip(p, e.color, '${e.name} ${s.doneInEpic(e.id)}/${s.ofEpic(e.id).length}'),
      ]),
    ]));

    final focus = Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Heading('Focus', sub: 'Your session rises like the sun'),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 4, children: [for (final m in [15, 25, 50]) ChoiceChip(
        label: Text('${m}m'), selected: s.focusMinutes.value == m, onSelected: (_) => s.setFocusMinutes(m))]),
      const SizedBox(height: 10),
      _Sunrise(fraction: s.focusFraction, clock: s.clock, p: p),
      const SizedBox(height: 14),
      Text('Focus on', style: TextStyle(color: p.sub, fontSize: 11)),
      const SizedBox(height: 4),
      DropdownButtonFormField<String>(
        initialValue: s.focusIssue.value, isExpanded: true, dropdownColor: p.dark ? const Color(0xFF241552) : Colors.white,
        decoration: InputDecoration(isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
        items: [for (final i in s.openIssues()) DropdownMenuItem(value: i.id, child: Text('${i.id} · ${i.title}', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)))],
        onChanged: (v) => s.setFocusIssue(v!),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: GoldButton(s.running.value ? 'Pause' : 'Start focus', icon: s.running.value ? Icons.pause : Icons.play_arrow, onTap: s.toggleFocus)),
        const SizedBox(width: 8),
        IconButton(onPressed: s.resetFocus, icon: const Icon(Icons.refresh)),
      ]),
      const SizedBox(height: 8),
      Text('Focused today: ${s.focusedToday.value} min · ${s.sessions.value} sessions', style: TextStyle(color: p.sub, fontSize: 11)),
    ]));

    final mine = s.openIssues().where((i) => ['Mara', 'Sol', 'Dev'].contains(i.who)).take(4).toList();
    final issuesCard = Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Heading('Your issues', sub: '${mine.length} open in Sprint 24 · tick one off', trailing: TextButton(onPressed: () => s.setTab(1), child: const Text('On the board'))),
      const SizedBox(height: 8),
      for (final i in mine) _IssueRow(i),
    ]));

    final sprint = Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Heading('Sprint 24', sub: 'Ship offline sync and the widgets in 4.2 without a regression in crash-free sessions.'),
      const SizedBox(height: 16),
      Center(child: Ring(value: s.progress, size: 130, color: p.accent, child: Text('${(s.progress * 100).round()}%', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: p.text)))),
      const SizedBox(height: 10),
      Center(child: Text('${s.donePts} of ${s.totalPts} pts', style: TextStyle(color: p.sub, fontSize: 12))),
    ]));

    final next = Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Heading('Up next', sub: '4 on your calendar'),
      const SizedBox(height: 10),
      for (final e in const [['Standup', '9:30 AM', 'Mara,Dev,Sol,Ayo'], ['1:1 Mara / Dev', '11:00 AM', 'Mara,Dev'], ['Release review 4.2', '2:00 PM', 'Mara,Jun,Ren'], ['Planning 25', '4:30 PM', 'Mara,Ilse']])
        Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
          Container(width: 3, height: 34, decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e[0], style: TextStyle(color: p.text, fontWeight: FontWeight.w600, fontSize: 13)), Text(e[1], style: TextStyle(color: p.sub, fontSize: 11))])),
          for (final n in e[2].split(',')) Padding(padding: const EdgeInsets.only(left: 2), child: Avatar(n, size: 18)),
        ])),
    ]));

    return ListView(padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 8, wide ? 28 : 16, 32), children: [
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, runSpacing: 10, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$greet, Mara', style: TextStyle(fontSize: wide ? 40 : 30, fontWeight: FontWeight.w800, color: p.text, letterSpacing: -1)),
          Text('Sprint 24 is on day 10 of 14 · $left of ${s.totalPts} points left · release 4.2 in 2 days', style: TextStyle(color: p.sub, fontSize: 13)),
        ]),
        Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
          OutlinedButton.icon(onPressed: () => s.setTab(1), icon: const Icon(Icons.view_kanban_outlined, size: 16), label: const Text('Open board')),
          GoldButton('New issue', icon: Icons.add, onTap: () => s.showToast('New issue — coming soon')),
        ]),
      ]),
      const SizedBox(height: 20),
      if (wide) ...[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 5, child: orbit), const SizedBox(width: 18), Expanded(flex: 3, child: focus)]),
        const SizedBox(height: 18),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: issuesCard), const SizedBox(width: 18), Expanded(child: sprint), const SizedBox(width: 18), Expanded(child: next)]),
      ] else ...[
        orbit, const SizedBox(height: 14), focus, const SizedBox(height: 14), issuesCard, const SizedBox(height: 14), sprint, const SizedBox(height: 14), next,
      ],
    ]);
  });

  Widget _chip(Pal p, Color c, String t) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: p.glass, border: Border.all(color: p.glassBorder)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 7, height: 7, decoration: BoxDecoration(color: c, shape: BoxShape.circle)), const SizedBox(width: 6), Text(t, style: TextStyle(color: p.text, fontSize: 11))]));
}

class _IssueRow extends StatelessWidget {
  final Issue i;
  const _IssueRow(this.i);
  @override
  Widget build(BuildContext context) {
    final s = getIt<AppController>(), p = Pal.of(context), e = epicOf(i.epicId);
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: InkWell(
      borderRadius: BorderRadius.circular(14), onTap: () => s.toggleDone(i),
      child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: p.glass),
        child: Row(children: [
          AnimatedContainer(duration: const Duration(milliseconds: 250), width: 22, height: 22,
              decoration: BoxDecoration(shape: BoxShape.circle, color: i.status == Status.done ? p.accent : Colors.transparent, border: Border.all(color: p.sub)),
              child: i.status == Status.done ? const Icon(Icons.check, size: 14, color: Colors.black87) : null),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(i.title, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.text, fontWeight: FontWeight.w600, fontSize: 13)),
            Text('${i.id} · ${e.name}', style: TextStyle(color: p.sub, fontSize: 10)),
          ])),
          Text('${i.pts}', style: TextStyle(color: p.sub, fontSize: 12)),
        ])),
    ));
  }
}

class _Sunrise extends StatelessWidget {
  final double fraction; final String clock; final Pal p;
  const _Sunrise({required this.fraction, required this.clock, required this.p});
  @override
  Widget build(BuildContext context) => ClipRRect(borderRadius: BorderRadius.circular(18), child: Container(height: 120,
    decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1A1346), Color(0xFF5B3A7A)])),
    child: Stack(children: [
      Positioned.fill(child: Align(alignment: Alignment(0, 1.6 - fraction * 1.5), child: Container(width: 110, height: 110, decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: RadialGradient(colors: [const Color(0xFFFFD27A), const Color(0xFFFF9A5C).withValues(alpha: .6), Colors.transparent]))))),
      Positioned(left: 14, bottom: 12, child: Text(clock, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800))),
      Positioned(right: 14, bottom: 16, child: Text(fraction < .5 ? 'Before dawn' : 'Sunrise', style: const TextStyle(color: Colors.white70, fontSize: 11))),
    ])));
}
