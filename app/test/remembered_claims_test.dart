import 'package:asphalt/remembered_claims.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('moves the old claim_id into the list', () async {
    SharedPreferences.setMockInitialValues({'claim_id': 'abc'});

    expect(await RememberedClaims().ids(), ['abc']);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('claim_id'), isNull);
  });

  test('adding an id twice stores it once', () async {
    SharedPreferences.setMockInitialValues({
      'claim_ids': <String>['abc'],
    });

    final claims = RememberedClaims();
    await claims.add('abc');

    expect(await claims.ids(), ['abc']);
  });

  test('remove deletes only that id', () async {
    SharedPreferences.setMockInitialValues({
      'claim_ids': <String>['a', 'b'],
    });

    final claims = RememberedClaims();
    await claims.remove('a');

    expect(await claims.ids(), ['b']);
  });
}
