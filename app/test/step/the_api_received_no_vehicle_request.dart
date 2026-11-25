import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API received no vehicle request
Future<void> theApiReceivedNoVehicleRequest(WidgetTester tester) async {
  final vehicles = fakeApi.requests.where(
    (request) =>
        request.method == 'POST' && request.url.path.endsWith('/vehicles'),
  );
  expect(vehicles, isEmpty);
}
