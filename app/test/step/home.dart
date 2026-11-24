import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// True while a scenario builds its list of remembered claims one Given at a time.
bool buildingRememberedList = false;

/// Starts a fresh phone and API for a home scenario, remembering [claims].
void freshHome({List<Map<String, Object?>> claims = const []}) {
  fakeApi = FakeClaimsApi(claims: claims);
  fakeDevice = FakeDevice();
  SharedPreferences.setMockInitialValues({
    if (claims.isNotEmpty)
      'claim_ids': [for (final claim in claims) claim['id']! as String],
  });
  buildingRememberedList = false;
}

/// Puts [id] at the end of the list the phone remembers.
Future<void> rememberId(String id) async {
  final prefs = await SharedPreferences.getInstance();
  final ids = prefs.getStringList('claim_ids') ?? <String>[];
  await prefs.setStringList('claim_ids', [...ids, id]);
}

/// The ids the phone remembers in the current scenario.
Future<List<String>> rememberedIds() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getStringList('claim_ids') ?? const [];
}
