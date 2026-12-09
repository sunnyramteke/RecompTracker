import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

var _registered = false;

/// Shows the Manrope OFL on the licences screen. Idempotent.
void registerFontLicences() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Manrope',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
}
