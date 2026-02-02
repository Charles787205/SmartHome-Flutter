import 'package:flutter/material.dart';
import 'package:smart_home/core/di/locator.dart';
import 'package:smart_home/models/switch_model.dart';
import 'package:smart_home/services/switch_service.dart';
import 'package:smart_home/models/device_model.dart';
import 'package:smart_home/state/device_state.dart';

class SwitchState extends ChangeNotifier {
  final SwitchService _service = locator<SwitchService>();
  DeviceState? _deviceState;

  void setDeviceState(DeviceState deviceState) {
    _deviceState = deviceState;
  }

  SwitchModel? getSwitch(int pin) => _service.getSwitchByPin(pin);

  bool isSwitchOn(int pin) => _service.getSwitchByPin(pin)?.isOn ?? false;

  String getName(int pin) => _service.getSwitchByPin(pin)?.name ?? '';

  List<SwitchModel> getAllSwitches() => _service.getAllSwitches();

  void notifyListeners() {
    super.notifyListeners();
  }

  Future<bool> addSwitch(SwitchModel switchModel) async {
    final success = await _service.createSwitch(switchModel);
    if (success) {
      _deviceState?.markPendingChanges();
      notifyListeners();
    }
    return success;
  }

  Future<List<SwitchModel>> getSwitches(Device device) async {
    return await _service.getSwitches(device);
  }

  Future<bool> toggleSwitch(SwitchModel switchModel) async {
    final success = await _service.toggleSwitch(switchModel);
    if (success) {}
    return success;
  }

  Future<bool> deleteSwitch(SwitchModel switchModel) async {
    final success = await _service.deleteSwitch(switchModel);
    if (success) {
      _deviceState?.markPendingChanges();
      notifyListeners();
    }
    return success;
  }

  Future<bool> updateSwitchName(SwitchModel switchModel, String newName) async {
    final success = await _service.updateSwitchName(switchModel, newName);
    if (success) {
      _deviceState?.markPendingChanges();
      notifyListeners();
    }
    return success;
  }
}
