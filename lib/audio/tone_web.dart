import 'dart:async';

import 'package:web/web.dart' as web;

/// A square wave through Web Audio. The audio context starts on the first
/// note, which follows a click (Run or Step), as browsers require.
class Tone {
  /// Whether this platform makes a sound at all.
  static const bool audible = true;

  web.AudioContext? _context;
  web.OscillatorNode? _oscillator;
  Timer? _blip;

  void play(double hz) {
    _blip?.cancel();
    final context = _context ??= web.AudioContext();
    if (context.state == 'suspended') context.resume();
    var oscillator = _oscillator;
    if (oscillator == null) {
      oscillator = context.createOscillator()..type = 'square';
      // Square waves are loud: keep it gentle for a classroom.
      final gain = context.createGain()..gain.value = 0.04;
      oscillator.connect(gain);
      gain.connect(context.destination);
      oscillator.start();
      _oscillator = oscillator;
    }
    oscillator.frequency.setValueAtTime(hz, context.currentTime);
  }

  /// [hz] for a moment, e.g. when a single step changes the note.
  void blip(double hz) {
    play(hz);
    _blip = Timer(const Duration(milliseconds: 250), stop);
  }

  void stop() {
    _blip?.cancel();
    _oscillator
      ?..stop()
      ..disconnect();
    _oscillator = null;
  }

  void dispose() {
    stop();
    _context?.close();
    _context = null;
  }
}
