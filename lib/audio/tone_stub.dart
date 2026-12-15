/// No sound outside the browser.
class Tone {
  /// Whether this platform makes a sound at all.
  static const bool audible = false;

  void play(double hz) {}

  /// [hz] for a moment, e.g. when a single step changes the note.
  void blip(double hz) {}

  void stop() {}

  void dispose() {}
}
