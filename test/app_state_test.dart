import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/data.dart';

void main() {
  test('progres awal 1 dari 5 modul = 20%', () {
    final s = AppState();
    expect(s.completed, 1);
    expect(s.percent, 20);
  });

  test('finishModule menaikkan progres dan tidak menurunkannya', () {
    final s = AppState();
    s.finishModule(1);
    expect(s.completed, 2);
    s.finishModule(0);
    expect(s.completed, 2);
  });

  test('statusOf: done, active, locked', () {
    final s = AppState();
    expect(s.statusOf(0), ModuleStatus.done);
    expect(s.statusOf(1), ModuleStatus.active);
    expect(s.statusOf(2), ModuleStatus.locked);
  });
}
