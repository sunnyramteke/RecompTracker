import 'package:flutter/services.dart';

/// SPEC 08 Haptics: the four events.
abstract final class AppHaptics {
  static Future<void> setDone() => HapticFeedback.mediumImpact();
  static Future<void> stepperChange() => HapticFeedback.selectionClick();
  static Future<void> personalBest() => HapticFeedback.heavyImpact();

  /// 3 heavy impacts, 150 ms apart. The sound is the caller's job (needs the silent-mode check).
  static Future<void> restEnd() async {
    for (var i = 0; i < 3; i++) {
      if (i > 0) await Future<void>.delayed(const Duration(milliseconds: 150));
      await HapticFeedback.heavyImpact();
    }
  }
}
