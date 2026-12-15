import 'package:flutter/foundation.dart';

import '../core/io/buzzer.dart';
import 'tone.dart';

/// Turns the buzzer's note into sound: held while the clock runs, a short
/// blip when a single step starts a note, nothing when muted.
class BuzzerSound {
  BuzzerSound([Tone? tone]) : _tone = tone ?? Tone();

  final Tone _tone;

  /// The mute button on the buzzer card; shared, so it survives rebuilds.
  static final muted = ValueNotifier<bool>(false);

  /// Note sounding now, 0 for none.
  int _playing = 0;

  /// The buzzer's note at the last update, to spot a change while stepping.
  int _last = 0;

  /// Call whenever the board may have changed: [note] is the buzzer's,
  /// [running] whether the clock runs.
  void update({required int note, required bool running}) {
    final changed = note != _last;
    _last = note;
    if (muted.value) return _silence();
    if (running) {
      if (note == _playing) return;
      _playing = note;
      note == 0 ? _tone.stop() : _tone.play(Buzzer.frequency(note));
      return;
    }
    // Paused: no held note, but a step that starts one is heard.
    if (_playing != 0) _silence();
    if (changed && note != 0) _tone.blip(Buzzer.frequency(note));
  }

  void _silence() {
    if (_playing != 0) _tone.stop();
    _playing = 0;
  }

  void dispose() => _tone.dispose();
}
