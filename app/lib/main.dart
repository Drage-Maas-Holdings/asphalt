import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'config.dart';
import 'device.dart';
import 'home.dart';
import 'remembered_claims.dart';
import 'theme.dart';

void main() {
  runApp(App(api: ApiClient(Uri.parse(apiBaseUrl)), device: PhoneDevice()));
}

class App extends StatelessWidget {
  const App({super.key, required this.api, required this.device});

  final ApiClient api;
  final Device device;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'asphalt',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: ClaimsHome(
        api: api,
        device: device,
        remembered: RememberedClaims(),
      ),
    );
  }
}
