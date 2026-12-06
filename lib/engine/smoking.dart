import 'dart:math';

import '../plan/plan.dart';

/// SPEC §5.9: baseline minus 1 per week, zero from week 10.
int cigaretteTarget(Plan plan, int week) => max(0, plan.smoking.baselinePerDay - week);
