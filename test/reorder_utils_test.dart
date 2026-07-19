import 'package:accessible_reorder/accessible_reorder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('reorderedCopyByIndex', () {
    test('moves forward using final-index semantics', () {
      expect(reorderedCopyByIndex(['a', 'b', 'c'], fromIndex: 0, toIndex: 2), [
        'b',
        'c',
        'a',
      ]);
    });

    test('moves backward using final-index semantics', () {
      expect(reorderedCopyByIndex(['a', 'b', 'c'], fromIndex: 2, toIndex: 0), [
        'c',
        'a',
        'b',
      ]);
    });

    test('does not mutate the input', () {
      final source = ['a', 'b', 'c'];
      final result = reorderedCopyByIndex(source, fromIndex: 0, toIndex: 1);

      expect(source, ['a', 'b', 'c']);
      expect(result, ['b', 'a', 'c']);
    });

    test('rejects indexes outside the list', () {
      expect(
        () => reorderedCopyByIndex(['a'], fromIndex: 1, toIndex: 0),
        throwsRangeError,
      );
      expect(
        () => reorderedCopyByIndex(['a'], fromIndex: 0, toIndex: 1),
        throwsRangeError,
      );
    });
  });
}
