import 'package:flutter_test/flutter_test.dart';
import 'package:kekal_apps/utils.dart';

void main() {
  test('rupiah memformat angka dengan pemisah ribuan', () {
    expect(rupiah(1000000), contains('1.000.000'));
  });
}
