import 'dart:convert';

import 'package:smart_home/models/switch_model.dart';
import 'package:uuid/uuid.dart';
import 'package:smart_home/models/device_model.dart';
import 'package:http/http.dart' as http;

class SwitchService {
  // Cache switches in memory
  final Map<int, SwitchModel> _switchCache = {};

  SwitchService();
  Future<bool> saveSwitchState(SwitchModel switchModel) async {
    try {
      final deviceUrl = switchModel.device?.url;
      if (deviceUrl == null) {
        print('Error: Device URL is null');
        return false;
      }

      final response = await http.post(
        Uri.parse("http://$deviceUrl/updateSwitchState"),
        headers: {'Content-Type': "application/x-www-form-urlencoded"},
        body: {
          "pin": switchModel.pin ?? '',
          "isOn": switchModel.isOn ? '1' : '0',
        },
      );

      if (response.statusCode == 200 && switchModel.pin != null) {
        _switchCache[switchModel.pin!] = switchModel;
        return true;
      }
      return false;
    } catch (e) {
      print('Error saving switch state: $e');
      return false;
    }
  }

  List<SwitchModel> getAllSwitches() {
    return _switchCache.values.toList();
  }

  Future<List<SwitchModel>> getSwitches(Device device) async {
    try {
      final response = await http.get(
        Uri.parse("http://${device.url}/getSwitches"),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final switches = data.map((item) {
          final switchModel = SwitchModel.fromJson(
            item as Map<String, dynamic>,
          );
          return SwitchModel(
            id: switchModel.id,
            pin: switchModel.pin,
            name: switchModel.name,
            isOn: switchModel.isOn,
            device: device,
          );
        }).toList();

        // Update cache with fetched switches
        for (var switchModel in switches) {
          if (switchModel.pin != null) {
            _switchCache[switchModel.pin!] = switchModel;
          }
        }

        return switches;
      } else {
        throw Exception('Failed to load switches from device');
      }
    } catch (e) {
      print('Error getting switches: $e');
      return [];
    }
  }

  SwitchModel? getSwitchByPin(int pin) {
    return _switchCache[pin];
  }

  Future<bool> toggleSwitch(SwitchModel switchModel) async {
    try {
      final deviceUrl = switchModel.device?.url;
      if (deviceUrl == null) {
        print('Error: Device URL is null');
        return false;
      }

      final response = await http.post(
        Uri.parse("http://$deviceUrl/toggleSwitch"),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {"pin": switchModel.pin.toString()},
      );

      if (response.statusCode == 200) {
        switchModel.isOn = !switchModel.isOn;
        if (switchModel.pin != null) {
          _switchCache[switchModel.pin!] = switchModel;
        }
        return true;
      }
      return false;
    } catch (e) {
      print('Error toggling switch: $e');
      return false;
    }
  }

  Future<bool> deleteSwitch(SwitchModel switchModel) async {
    try {
      final deviceUrl = switchModel.device?.url;
      if (deviceUrl == null) {
        print('Error: Device URL is null');
        return false;
      }

      final response = await http.post(
        Uri.parse("http://$deviceUrl/deleteSwitch"),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {"pin": switchModel.pin.toString()},
      );

      if (response.statusCode == 200) {
        if (switchModel.pin != null) {
          _switchCache.remove(switchModel.pin!);
        }
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting switch: $e');
      return false;
    }
  }

  Future<bool> updateSwitchName(SwitchModel switchModel, String newName) async {
    try {
      final deviceUrl = switchModel.device?.url;
      if (deviceUrl == null) {
        print('Error: Device URL is null');
        return false;
      }

      final response = await http.post(
        Uri.parse("http://$deviceUrl/updateSwitchName"),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {"pin": switchModel.pin.toString(), "name": newName},
      );

      if (response.statusCode == 200) {
        final updatedSwitch = SwitchModel(
          id: switchModel.id,
          pin: switchModel.pin,
          name: newName,
          device: switchModel.device,
          isOn: switchModel.isOn,
        );
        if (switchModel.pin != null) {
          _switchCache[switchModel.pin!] = updatedSwitch;
        }
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating switch name: $e');
      return false;
    }
  }

  Future<bool> createSwitch(SwitchModel switchModel) async {
    try {
      final deviceUrl = switchModel.device?.url;
      if (deviceUrl == null) {
        print('Error: Device URL is null');
        return false;
      }

      print('Creating switch: ${switchModel.name} on pin ${switchModel.pin}');
      print('Device URL: $deviceUrl');

      final id = switchModel.id ?? Uuid().v4();
      final response = await http.post(
        Uri.parse("http://$deviceUrl/addSwitch"),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'name': switchModel.name, 'pin': switchModel.pin.toString()},
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final switchWithId = SwitchModel(
          name: switchModel.name,
          pin: switchModel.pin,
          device: switchModel.device,
          isOn: switchModel.isOn,
        );
        _switchCache[switchModel.pin!] = switchWithId;
        print('Switch added successfully to cache');
        return true;
      }
      print('Failed: Response status was ${response.statusCode}');
      return false;
    } catch (e) {
      print('Error creating switch: $e');
      return false;
    }
  }
}
