import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

/// Usage: I drag the map 100 px left
Future<void> iDragTheMap100PxLeft(WidgetTester tester) async {
  await tester.drag(find.byType(FlutterMap), const Offset(-100, 0));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
