import 'package:get_it/get_it.dart';

import 'package:smart_home/services/switch_service.dart';
import 'package:smart_home/services/device_service.dart';
import 'package:smart_home/state/device_state.dart';

final locator = GetIt.instance;

Future<void> setupLocator() async {
  locator.registerLazySingleton<SwitchService>(() => SwitchService());
  locator.registerLazySingleton<DeviceService>(() => DeviceService());
  locator.registerLazySingleton<DeviceState>(() => DeviceState());
}
