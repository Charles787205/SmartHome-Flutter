import 'package:flutter/material.dart';
import 'package:smart_home/models/switch_model.dart';
import 'package:smart_home/state/device_state.dart';
import 'themes/app_themes.dart';
import 'screens/home_page.dart';
import 'core/constants/routes.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/di/locator.dart';
import 'package:smart_home/services/switch_service.dart';
import 'package:provider/provider.dart';
import 'package:smart_home/state/switch_state.dart';
import 'screens/add_switch_page.dart';
import 'screens/switch_controller_setup_page.dart';

void main() async {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.addSwitch,
        builder: (context, state) => const AddSwitchPage(),
      ),
      GoRoute(
        path: AppRoutes.switchControllerSetup,
        builder: (context, state) => const SwitchControllerSetupPage(),
      ),
    ],
  );
  WidgetsFlutterBinding.ensureInitialized();

  await setupLocator();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SwitchState()),
        ChangeNotifierProvider(create: (_) => DeviceState()),
      ],
      child: MyApp(router: router),
    ),
  );
}

class MyApp extends StatelessWidget {
  final GoRouter router;
  const MyApp({required this.router, super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      title: 'SmartHome',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
    );
  }
}
