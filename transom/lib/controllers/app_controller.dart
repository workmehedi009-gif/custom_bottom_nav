import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data.dart';

/// Single source of truth for the whole app. Widgets only read from here
/// (inside `Obx`) and call its methods; they hold no business state.
class AppController extends GetxController {
  // ── appearance / navigation ──────────────────────────────────────────
  final dark = true.obs;
  final tab = 0.obs; // 0 today, 1 board, 2 epics
  final selectedEpic = 'sync'.obs;

  // ── data ─────────────────────────────────────────────────────────────
  final issues = <Issue>[].obs;

  // ── board filters ────────────────────────────────────────────────────
  final query = ''.obs;
  final person = RxnString();
  final epicFilter = RxnString();

  // ── toast ────────────────────────────────────────────────────────────
  final toast = RxnString();
  VoidCallback? _undo;
  Timer? _toastTimer;

  // ── focus timer ──────────────────────────────────────────────────────
  final focusMinutes = 25.obs;
  final remaining = (25 * 60).obs;
  final running = false.obs;
  final sessions = 0.obs;
  final focusedToday = 0.obs;
  final focusIssue = 'SRCH-22'.obs;
  Timer? _ticker;

  @override
  void onInit() {
    super.onInit();
    issues.assignAll(seedIssues());
  }

  @override
  void onClose() {
    _ticker?.cancel();
    _toastTimer?.cancel();
    super.onClose();
  }

  // ── navigation / theme ───────────────────────────────────────────────
  void setTab(int i) => tab.value = i;
  void toggleTheme() => dark.toggle();
  void selectEpic(String id) => selectedEpic.value = id;
  void openEpic(String id) {
    selectedEpic.value = id;
    tab.value = 2;
  }

  // ── queries ──────────────────────────────────────────────────────────
  List<Issue> by(Status s) => issues.where((i) => i.status == s).toList();
  List<Issue> visible(Status s) => by(s).where(_match).toList();
  List<Issue> openIssues() => issues.where((i) => i.status != Status.done).toList();
  List<Issue> ofEpic(String id) => issues.where((i) => i.epicId == id).toList();
  int doneInEpic(String id) => issues.where((i) => i.epicId == id && i.status == Status.done).length;
  int get totalPts => issues.fold(0, (a, i) => a + i.pts);
  int get donePts => by(Status.done).fold(0, (a, i) => a + i.pts);
  double get progress => totalPts == 0 ? 0 : donePts / totalPts;

  bool _match(Issue i) {
    final q = query.value.toLowerCase();
    return (q.isEmpty || i.title.toLowerCase().contains(q) || i.id.toLowerCase().contains(q)) &&
        (person.value == null || i.who == person.value) &&
        (epicFilter.value == null || i.epicId == epicFilter.value);
  }

  // ── filters ──────────────────────────────────────────────────────────
  void setQuery(String v) => query.value = v;
  void togglePerson(String n) => person.value = person.value == n ? null : n;
  void toggleEpicFilter(String id) => epicFilter.value = epicFilter.value == id ? null : id;

  // ── board actions ────────────────────────────────────────────────────
  /// Moves [i] into column [s]. With [target], places it before that card
  /// (or after it when [after] is true); otherwise at the end of the list.
  void move(Issue i, Status s, {Issue? target, bool after = false}) {
    if (target == i) return;
    final from = i.status;
    final oldIndex = issues.indexOf(i);
    issues.remove(i);
    i.status = s;
    if (target == null) {
      issues.add(i);
    } else {
      final t = issues.indexOf(target);
      issues.insert(after ? t + 1 : t, i);
    }
    issues.refresh();
    if (from != s) {
      showToast(
        s == Status.done ? '${i.id} done — another star in the sprint' : '${i.id} moved to ${s.label}',
        undo: () {
          issues.remove(i);
          i.status = from;
          issues.insert(oldIndex.clamp(0, issues.length), i);
          issues.refresh();
        },
      );
    }
  }

  void toggleDone(Issue i) => move(i, i.status == Status.done ? Status.todo : Status.done);

  // ── toast ────────────────────────────────────────────────────────────
  void showToast(String msg, {VoidCallback? undo}) {
    toast.value = msg;
    _undo = undo;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 4), () => toast.value = null);
  }

  void undoToast() {
    _undo?.call();
    _undo = null;
    toast.value = null;
  }

  // ── focus timer ──────────────────────────────────────────────────────
  void setFocusMinutes(int m) {
    if (running.value) return;
    focusMinutes.value = m;
    remaining.value = m * 60;
  }

  void setFocusIssue(String id) => focusIssue.value = id;

  void toggleFocus() {
    if (running.value) {
      _ticker?.cancel();
      running.value = false;
      return;
    }
    running.value = true;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      remaining.value--;
      if (remaining.value <= 0) {
        _ticker?.cancel();
        running.value = false;
        sessions.value++;
        focusedToday.value += focusMinutes.value;
        remaining.value = focusMinutes.value * 60;
        showToast('Focus session complete');
      }
    });
  }

  void resetFocus() {
    _ticker?.cancel();
    running.value = false;
    remaining.value = focusMinutes.value * 60;
  }

  String get clock => '${(remaining.value ~/ 60).toString().padLeft(2, '0')}:${(remaining.value % 60).toString().padLeft(2, '0')}';
  double get focusFraction => 1 - remaining.value / (focusMinutes.value * 60);
}
