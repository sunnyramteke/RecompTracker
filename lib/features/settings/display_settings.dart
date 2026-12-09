import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

const kGlassEffects = 'glass_effects'; // '0' = off, default on
const kDoctorPhone = 'doctor_phone'; // empty = not set

final glassEffectsProvider = Provider<bool>(
  (ref) => ref.watch(appSettingsProvider)[kGlassEffects] != '0',
);

final doctorPhoneProvider = Provider<String?>((ref) {
  final v = ref.watch(appSettingsProvider)[kDoctorPhone]?.trim();
  return v == null || v.isEmpty ? null : v;
});
