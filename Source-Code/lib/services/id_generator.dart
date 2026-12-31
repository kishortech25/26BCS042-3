/// Generates stable, unique, human-readable IDs offline (no external packages).
abstract final class IdGenerator {
  static int _counter = 0;

  static String next(String prefix) {
    _counter += 1;
    final micros = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final seq = _counter.toRadixString(36).padLeft(3, '0');
    return '${prefix}_${micros}_$seq';
  }
}
