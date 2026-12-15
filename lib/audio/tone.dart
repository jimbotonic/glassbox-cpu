/// A square-wave tone for the buzzer: Web Audio in the browser, silent
/// elsewhere (the buzzer card still shows the note).
library;

export 'tone_stub.dart' if (dart.library.js_interop) 'tone_web.dart';
