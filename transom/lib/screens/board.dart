import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../di/locator.dart';
import '../widgets/common.dart';

class Board extends StatelessWidget {
  final bool wide;
  const Board({super.key, required this.wide});

  @override
  Widget build(BuildContext context) => Obx(() {
        final s = getIt<AppController>(), p = Pal.of(context);
        final w = wide;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: EdgeInsets.symmetric(horizontal: w ? 28 : 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Sprint 24 board', style: TextStyle(fontSize: w ? 40 : 28, fontWeight: FontWeight.w800, color: p.text, letterSpacing: -1)),
            Text('Day 10 of 14 · ${s.donePts} of ${s.totalPts} points done · drag a card between columns', style: TextStyle(color: p.sub, fontSize: 13)),
            const SizedBox(height: 14),
            SizedBox(height: 40, child: TextField(onChanged: s.setQuery, decoration: InputDecoration(hintText: 'Filter cards', prefixIcon: const Icon(Icons.search, size: 18), isDense: true, filled: true, fillColor: p.glass, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)))),
            const SizedBox(height: 10),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              for (final n in people) Padding(padding: const EdgeInsets.only(right: 6), child: FilterChip(
                avatar: Avatar(n, size: 18), label: Text(n), selected: s.person.value == n, onSelected: (_) => s.togglePerson(n))),
            ])),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              for (final e in epics) Padding(padding: const EdgeInsets.only(right: 6), child: FilterChip(
                avatar: CircleAvatar(radius: 4, backgroundColor: e.color), label: Text(e.name), selected: s.epicFilter.value == e.id, onSelected: (_) => s.toggleEpicFilter(e.id))),
            ])),
          ])),
          const SizedBox(height: 10),
          Expanded(child: ListView(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: w ? 28 : 16), children: [
            for (final st in Status.values) _Column(st, s.visible(st), w),
          ])),
        ]);
      });
}

class _Column extends StatelessWidget {
  final Status st; final List<Issue> items; final bool wide;
  const _Column(this.st, this.items, this.wide);
  @override
  Widget build(BuildContext context) {
    final s = getIt<AppController>(), p = Pal.of(context);
    final pts = items.fold(0, (a, i) => a + i.pts);
    return DragTarget<Issue>(
      onWillAcceptWithDetails: (d) => true,
      onAcceptWithDetails: (d) => s.move(d.data, st),
      builder: (ctx, cand, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: wide ? 280 : 280, margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: cand.isNotEmpty ? st.color.withValues(alpha: .18) : p.glass, border: Border.all(color: cand.isNotEmpty ? st.color : p.glassBorder)),
        child: Column(children: [
          Row(children: [
            Container(width: 9, height: 9, decoration: BoxDecoration(color: st.color, shape: BoxShape.circle)), const SizedBox(width: 8),
            Flexible(child: Text(st.label, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.text, fontWeight: FontWeight.w700, fontSize: 13))), const SizedBox(width: 6),
            Text('${items.length}', style: TextStyle(color: p.sub, fontSize: 11)), const Spacer(),
            Text('$pts pts', style: TextStyle(color: p.sub, fontSize: 11)),
          ]),
          const SizedBox(height: 10),
          Expanded(child: ListView(children: [
            if (cand.isNotEmpty && items.isEmpty)
              Container(
                height: 70, margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: st.color.withValues(alpha: .12), border: Border.all(color: st.color.withValues(alpha: .6))),
                alignment: Alignment.center,
                child: Text('Drop to move to ${st.label}', style: TextStyle(color: st.color, fontSize: 11)),
              ),
            for (final i in items) _Card(i),
          ])),
        ]),
      ),
    );
  }
}

class _Card extends StatefulWidget {
  final Issue i;
  const _Card(this.i);
  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  bool? _after; // null = no drag hovering; false = insert above; true = insert below
  Issue get i => widget.i;

  bool _isAfter(DragTargetDetails<Issue> d) {
    final box = context.findRenderObject() as RenderBox;
    // feedback top-left + roughly half a card ≈ pointer position
    final local = box.globalToLocal(d.offset + const Offset(118, 36));
    return local.dy > box.size.height / 2;
  }

  Widget card(BuildContext context, {bool ghost = false}) {
    final p = Pal.of(context), e = epicOf(i.epicId);
    return Opacity(opacity: ghost ? .4 : 1, child: Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12), width: 236,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: p.dark ? const Color(0xFF1E1B4B).withValues(alpha: .85) : Colors.white),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 3, height: 62, decoration: BoxDecoration(color: e.color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(i.id, style: TextStyle(color: p.sub, fontSize: 9, letterSpacing: .5)),
          const SizedBox(height: 3),
          Text(i.title, style: TextStyle(color: p.text, fontWeight: FontWeight.w600, fontSize: 13, decoration: i.status == Status.done ? TextDecoration.none : null)),
          const SizedBox(height: 8),
          Row(children: [
            Container(width: 6, height: 6, decoration: BoxDecoration(color: e.color, shape: BoxShape.circle)), const SizedBox(width: 5),
            Expanded(child: Text(e.name, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.sub, fontSize: 10))),
            Text('${i.pts}', style: TextStyle(color: p.sub, fontSize: 11)), const SizedBox(width: 6), Avatar(i.who, size: 20),
          ]),
        ])),
      ]),
    ));
  }
  @override
  Widget build(BuildContext context) {
    final inner = _draggable(context);
    final col = i.status.color;
    Widget bar() => Container(height: 4, margin: const EdgeInsets.only(bottom: 6), decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(4), boxShadow: [BoxShadow(color: col.withValues(alpha: .6), blurRadius: 8)]));
    return DragTarget<Issue>(
      onWillAcceptWithDetails: (d) => d.data != i,
      onMove: (d) { final a = _isAfter(d); if (a != _after) setState(() => _after = a); },
      onLeave: (_) => setState(() => _after = null),
      onAcceptWithDetails: (d) {
        final a = _isAfter(d);
        setState(() => _after = null);
        getIt<AppController>().move(d.data, i.status, target: i, after: a);
      },
      builder: (_, __, ___) => Column(children: [
        if (_after == false) bar(),
        inner,
        if (_after == true) bar(),
      ]),
    );
  }

  // Keep the pointer at a fixed spot on the dragged card so the drop position
  // (offset + this anchor) is exactly where the pointer is.
  static Offset _anchor(Draggable<Object> d, BuildContext c, Offset p) => const Offset(118, 36);

  Widget _draggable(BuildContext context) {
    final feedback = Transform.rotate(
      angle: .05,
      child: Material(
        color: Colors.transparent,
        elevation: 14,
        shadowColor: Colors.black,
        borderRadius: BorderRadius.circular(16),
        child: card(context),
      ),
    );
    final touch = defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.fuchsia;
    // Mouse/trackpad: drag instantly. Touch: short press so scrolling still works.
    if (touch) {
      return LongPressDraggable<Issue>(
        data: i,
        dragAnchorStrategy: _anchor,
        delay: const Duration(milliseconds: 120),
        feedback: feedback,
        childWhenDragging: card(context, ghost: true),
        child: card(context),
      );
    }
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: Draggable<Issue>(
        data: i,
        dragAnchorStrategy: _anchor,
        feedback: feedback,
        childWhenDragging: card(context, ghost: true),
        child: card(context),
      ),
    );
  }
}
