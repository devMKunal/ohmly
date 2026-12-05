import 'dart:math';

/// Makes new unique ids. Injected so tests get predictable ids.
abstract interface class IdGenerator {
  String newId();
}

/// Random (version 4) UUIDs, such as `1b4e28ba-2fa1-4d3b-a3f5-ef19b5a7633b`.
class UuidV4Generator implements IdGenerator {
  UuidV4Generator([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  static const _bytes = 16;
  static const _byteValues = 256;

  @override
  String newId() {
    final b = List<int>.generate(_bytes, (_) => _random.nextInt(_byteValues));
    b[6] = (b[6] & 0x0f) | 0x40; // version 4
    b[8] = (b[8] & 0x3f) | 0x80; // RFC 4122 variant
    final hex = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
