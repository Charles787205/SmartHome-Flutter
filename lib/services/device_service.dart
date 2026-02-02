import 'package:smart_home/core/utils/mdns.dart';
import 'package:smart_home/models/device_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DeviceService {
  final List<Device> _devices = [];

  Future<List<Device>> discoverDevices() async {
    final devices = await discoverESP32();
    _devices.clear();
    _devices.addAll(devices);
    return _devices;
  }

  Future<bool> setDeviceName(Device device, String name) async {
    final response = await http.post(
      Uri.parse("http://${device.url}/updateDeviceName"),
      headers: {'Content-Type': "application/x-www-form-urlencoded"},
      body: {"name": name},
    );
    return response.statusCode == 200;
  }

  Future<bool> restartDevice(Device device) async {
    try {
      final response = await http.post(
        Uri.parse("http://${device.url}/restart"),
        headers: {'Content-Type': "application/x-www-form-urlencoded"},
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error restarting device: $e');
      return false;
    }
  }
}
