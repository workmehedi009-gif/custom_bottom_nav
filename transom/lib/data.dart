import 'package:flutter/material.dart';

enum Status { todo, progress, review, done }

extension StatusX on Status {
  String get label => const ['To do', 'In progress', 'In review', 'Done'][index];
  Color get color => const [
        Color(0xFF8E8CE8),
        Color(0xFF4FC3F7),
        Color(0xFFB388FF),
        Color(0xFF4DD6A0)
      ][index];
}

class Epic {
  final String id, name, blurb, lead, ships;
  final Color color;
  final Offset pos; // 0..1 position in star map
  final double size;
  const Epic(this.id, this.name, this.blurb, this.lead, this.ships, this.color,
      this.pos, this.size);
}

class Issue {
  final String id, title, epicId, who;
  final int pts;
  Status status;
  Issue(this.id, this.title, this.epicId, this.pts, this.who, this.status);
}

const epics = <Epic>[
  Epic('sync', 'Offline sync', 'Inspectors keep working without signal; edits merge cleanly when they reconnect.', 'Dev Kapoor', '4.2 · 2 days', Color(0xFFFFB347), Offset(.32, .52), 62),
  Epic('wid', 'Home-screen widgets', "Today's inspections and a quick capture button on iOS and Android home screens.", 'Ayo Bello', '4.2 · 2 days', Color(0xFFFF5C93), Offset(.18, .30), 44),
  Epic('bill', 'Billing v2', 'Proration and plan changes mid-cycle without surprises.', 'Jun Park', '4.3 · 9 days', Color(0xFF4FC3F7), Offset(.62, .24), 46),
  Epic('plat', 'Platform health', 'Faster builds and fewer crashes across all targets.', 'Ren Ito', 'ongoing', Color(0xFFB0B7D6), Offset(.80, .46), 46),
  Epic('srch', 'Search', 'Typo-tolerant ranking for reports and issues.', 'Sol Vega', '4.3 · 9 days', Color(0xFF9B7BFF), Offset(.62, .72), 40),
  Epic('onb', 'Onboarding 2.0', 'A calmer first-run for new inspectors.', 'Ilse Moor', '4.4', Color(0xFF4DD6A0), Offset(.40, .84), 38),
];

Epic epicOf(String id) => epics.firstWhere((e) => e.id == id);

const people = ['Mara', 'Dev', 'Sol', 'Ayo', 'Jun', 'Ren', 'Ilse', 'Tomás'];
const peopleColors = <Color>[
  Color(0xFFFF6B8B), Color(0xFF5B8DEF), Color(0xFF7C6BF0), Color(0xFFB07CF0),
  Color(0xFFE96BC9), Color(0xFFF2C94C), Color(0xFFCBD84F), Color(0xFF4DD6A0),
];

List<Issue> seedIssues() => [
      Issue('SYNC-121', 'Conflict banner with keep-mine / keep-theirs', 'sync', 3, 'Sol', Status.todo),
      Issue('PLAT-192', 'Regression pass for 4.2', 'plat', 2, 'Ilse', Status.todo),
      Issue('WID-32', 'Widget deep links open the right report', 'wid', 2, 'Ayo', Status.todo),
      Issue('SRCH-22', 'Typo-tolerant ranking for report titles', 'srch', 3, 'Mara', Status.todo),
      Issue('SYNC-127', 'Accessibility pass on the conflict banner', 'sync', 1, 'Ren', Status.todo),
      Issue('PLAT-193', 'On-call runbook for sync incidents', 'plat', 1, 'Ayo', Status.todo),
      Issue('SYNC-118', 'Resolve edit conflicts on reconnect', 'sync', 5, 'Dev', Status.progress),
      Issue('SYNC-122', 'Photo uploads resume after app restart', 'sync', 5, 'Ayo', Status.progress),
      Issue('BILL-41', 'Proration for mid-cycle upgrades', 'bill', 3, 'Jun', Status.progress),
      Issue('PLAT-191', 'Cut Android build time below 6 minutes', 'plat', 3, 'Ilse', Status.progress),
      Issue('WID-31', 'iOS widget: quick capture', 'wid', 3, 'Sol', Status.review),
      Issue('SYNC-126', 'Review: retry queue backoff', 'sync', 1, 'Mara', Status.review),
      Issue('PLAT-190', 'Crash on rotating while signing a report', 'plat', 2, 'Sol', Status.done),
      Issue('SYNC-110', "Show 'saved offline' state on each report", 'sync', 1, 'Ayo', Status.done),
      Issue('SYNC-113', 'Flaky test: sync_merge_spec times out on CI', 'sync', 2, 'Ilse', Status.done),
      Issue('SYNC-119', 'Retry queue with exponential backoff', 'sync', 3, 'Dev', Status.done),
      Issue('WID-30', "Android widget: today's inspections", 'wid', 3, 'Ayo', Status.done),
      Issue('SYNC-115', 'Migration notes for 4.2', 'sync', 1, 'Mara', Status.done),
      Issue('SYNC-125', 'Sync telemetry dashboard', 'sync', 2, 'Dev', Status.todo),
    ];
