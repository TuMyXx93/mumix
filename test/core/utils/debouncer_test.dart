import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/utils/debouncer.dart';

void main() {
  testWidgets('executes action after configured delay', (tester) async {
    var calls = 0;
    final debouncer = Debouncer(delay: const Duration(milliseconds: 350));

    debouncer.run(() => calls++);
    await tester.pump(const Duration(milliseconds: 200));
    expect(calls, 0);

    await tester.pump(const Duration(milliseconds: 200));
    expect(calls, 1);
    debouncer.dispose();
  });

  testWidgets('cancels previous timer when rescheduled rapidly', (
    tester,
  ) async {
    final values = <int>[];
    final debouncer = Debouncer(delay: const Duration(milliseconds: 350));

    debouncer.run(() => values.add(1));
    await tester.pump(const Duration(milliseconds: 200));
    debouncer.run(() => values.add(2));

    await tester.pump(const Duration(milliseconds: 200));
    expect(values, isEmpty);

    await tester.pump(const Duration(milliseconds: 200));
    expect(values, [2]);
    debouncer.dispose();
  });

  testWidgets('dispose cancels pending callback without firing', (
    tester,
  ) async {
    var calls = 0;
    final debouncer = Debouncer(delay: const Duration(milliseconds: 350));

    debouncer.run(() => calls++);
    debouncer.dispose();

    await tester.pump(const Duration(milliseconds: 500));
    expect(calls, 0);
  });
}
