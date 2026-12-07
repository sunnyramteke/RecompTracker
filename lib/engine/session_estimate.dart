/// Estimated session length in minutes (05 §1): every set takes 45 s plus its
/// rest, plus a 10 min warm-up and a 6 min cool-down. [restSec] has one entry
/// per set (a circuit's rest sits on the last exercise of each round).
int estimateSessionMinutes(Iterable<int> restSec) {
  final work = restSec.fold<int>(0, (t, r) => t + 45 + r);
  return ((work + (10 + 6) * 60) / 60).round();
}
