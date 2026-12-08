import 'package:flutter_test/flutter_test.dart';
import 'package:nook/core/utils/ids.dart';

void main() {
  test('newId menghasilkan UUID v4 yang valid dan unik', () {
    final ids = List.generate(50, (_) => newId());
    expect(ids.toSet(), hasLength(50));
    for (final id in ids) {
      expect(isUuid(id), isTrue, reason: id);
    }
  });

  test('isUuid menolak id lama berbasis timestamp', () {
    expect(isUuid('1712345678901234'), isFalse);
    expect(isUuid(''), isFalse);
  });
}
