import 'package:flutter/material.dart';
import 'package:smart_home/core/di/locator.dart';
import 'package:smart_home/models/device_model.dart';
import 'package:smart_home/services/device_service.dart';

class DeviceState extends ChangeNotifier {
  final DeviceService _service = locator<DeviceService>();
  Device? _selectedDevice;
  int _pendingChangesCount = 0;

  Future<List<Device>> discoverDevices() async {
    final devices = await _service.discoverDevices();
    notifyListeners(); // triggers rebuild across the app
    return devices;
  }

  Device? get selectedDevice => _selectedDevice;
  bool get hasPendingChanges => _pendingChangesCount > 0;
  int get pendingChangesCount => _pendingChangesCount;

  set selectedDevice(Device? device) {
    _selectedDevice = device;
    _pendingChangesCount = 0; // Reset pending changes when switching devices
    notifyListeners();
  }

  void markPendingChanges() {
    _pendingChangesCount++;
    notifyListeners();
  }

  void clearPendingChanges() {
    _pendingChangesCount = 0;
    notifyListeners();
  }

  Future<bool> restartDevice() async {
    if (_selectedDevice == null) return false;
    final success = await _service.restartDevice(_selectedDevice!);
    if (success) {
      _pendingChangesCount = 0;
      notifyListeners();
    }
    return success;
  }

  Future<bool> setDeviceName(Device device, String name) async {
    final success = await _service.setDeviceName(device, name);
    if (success) {
      device.name = name;
      markPendingChanges();
    }
    return success;
  }
}
