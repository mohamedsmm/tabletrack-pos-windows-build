/// The licence model moved to `domain/` so the screens and the offscreen
/// render harness can read it without pulling in HTTP. This file stays as the
/// import path the rest of the app already uses.
library;

export '../domain/license_models.dart';
