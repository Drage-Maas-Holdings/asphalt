import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API refuses photographs with {'only JPEG and PNG photographs are accepted'}
Future<void> theApiRefusesPhotographsWith(
  WidgetTester tester,
  String param1,
) async {
  fakeApi.photoRefusal = param1;
}
