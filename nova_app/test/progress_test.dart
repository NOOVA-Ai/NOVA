import 'package:flutter_test/flutter_test.dart';
import 'package:nova_app/features/progress/store.dart';

void main() {
  test('أضعف مادة', () {
    final p = Progress(scores: {'math': [2, 10], 'physics': [8, 10]});
    expect(p.weakest, 'math');
    expect(p.rate('physics'), 0.8);
  });
}
