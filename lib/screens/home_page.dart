import 'package:flutter/material.dart';
import 'package:smart_home/core/constants/routes.dart';
import 'package:smart_home/models/device_model.dart';
import 'package:smart_home/state/switch_state.dart';
import 'package:smart_home/state/device_state.dart';
import 'package:smart_home/widgets/drawer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:smart_home/widgets/switch_card.dart';
import 'package:smart_home/core/utils/mdns.dart';
import 'package:smart_home/models/switch_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<List<Device>>? _devicesFuture;
  List<SwitchModel>? _switches;
  bool _isLoadingSwitches = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final switchState = context.read<SwitchState>();
      final deviceState = context.read<DeviceState>();
      switchState.setDeviceState(deviceState);
      _loadDevices();
    });
  }

  void _loadDevices() async {
    final deviceState = context.read<DeviceState>();
    final selectedUrl = deviceState.selectedDevice?.url;

    setState(() {
      _devicesFuture = deviceState.discoverDevices();
    });

    // After discovery, update selectedDevice to the new instance with same URL
    if (selectedUrl != null) {
      final devices = await _devicesFuture!;
      final matchingDevice = devices.firstWhere(
        (device) => device.url == selectedUrl,
        orElse: () => devices.isNotEmpty ? devices.first : Device(name: ''),
      );
      if (matchingDevice.url != null) {
        deviceState.selectedDevice = matchingDevice;
        _loadSwitches();
      }
    } else {
      // If no device selected and devices found, select the first one
      final devices = await _devicesFuture!;
      if (devices.isNotEmpty && deviceState.selectedDevice == null) {
        deviceState.selectedDevice = devices.first;
        _loadSwitches();
      }
    }
  }

  void _loadSwitches() async {
    final deviceState = context.read<DeviceState>();
    final switchState = context.read<SwitchState>();

    if (deviceState.selectedDevice == null) return;

    setState(() {
      _isLoadingSwitches = true;
    });

    final switches = await switchState.getSwitches(deviceState.selectedDevice!);

    setState(() {
      _switches = switches;
      _isLoadingSwitches = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final switchState = context.watch<SwitchState>();
    final deviceState = context.watch<DeviceState>();

    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder<List<Device>>(
          future: _devicesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Text('Discovering ESP32...');
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              return DropdownButton<Device>(
                hint: Text('Select ESP32'),
                isExpanded: true,
                dropdownColor: Theme.of(context).primaryColor,
                style: TextStyle(color: Colors.white, fontSize: 18),
                underline: SizedBox(),
                value: deviceState.selectedDevice,
                items: snapshot.data
                    ?.map(
                      (device) => DropdownMenuItem(
                        value: device,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.router,
                                color: Colors.white70,
                                size: 18,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      device.name,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 1),
                                    Text(
                                      device.url ?? '',
                                      style: TextStyle(
                                        color: Colors.white60,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (device) {
                  deviceState.selectedDevice = device;
                  _loadSwitches();
                },
              );
            } else {
              return Text('No ESP32 found');
            }
          },
        ),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadDevices),
        ],
      ),
      drawer: MyDrawer(),
      body: Column(
        children: [
          if (deviceState.selectedDevice != null)
            Card(
              margin: EdgeInsets.all(16),
              elevation: deviceState.hasPendingChanges ? 4 : 2,
              color: deviceState.hasPendingChanges
                  ? Colors.orange.shade50
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.restart_alt,
                      size: 32,
                      color: deviceState.hasPendingChanges
                          ? Colors.orange.shade900
                          : Colors.grey,
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Device Restart',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: deviceState.hasPendingChanges
                                  ? Colors.orange.shade900
                                  : null,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            deviceState.hasPendingChanges
                                ? '${deviceState.pendingChangesCount} pending change${deviceState.pendingChangesCount > 1 ? 's' : ''}'
                                : 'No pending changes',
                            style: TextStyle(
                              fontSize: 14,
                              color: deviceState.hasPendingChanges
                                  ? Colors.orange.shade700
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('Restart Device'),
                            content: Text(
                              deviceState.hasPendingChanges
                                  ? 'Restart the device to apply ${deviceState.pendingChangesCount} pending change${deviceState.pendingChangesCount > 1 ? 's' : ''}? The device will be offline for a few seconds.'
                                  : 'Are you sure you want to restart the device? This will force restart the device even though there are no pending changes.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text(
                                  deviceState.hasPendingChanges
                                      ? 'Restart'
                                      : 'Force Restart',
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: deviceState.hasPendingChanges
                                      ? null
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true && context.mounted) {
                          final success = await deviceState.restartDevice();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Device restarting... Please wait a few seconds and refresh.'
                                      : 'Failed to restart device',
                                ),
                              ),
                            );
                          }
                        }
                      },
                      icon: Icon(Icons.restart_alt, size: 18),
                      label: Text('Restart'),
                      style: FilledButton.styleFrom(
                        backgroundColor: deviceState.hasPendingChanges
                            ? Colors.orange
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: deviceState.selectedDevice == null
                ? Center(
                    child: Text(
                      'Please select an ESP32 device from the top dropdown.',
                    ),
                  )
                : _isLoadingSwitches
                ? Center(child: CircularProgressIndicator())
                : _switches == null || _switches!.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('No switches found for this device.'),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadSwitches,
                          icon: Icon(Icons.refresh),
                          label: Text('Refresh'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15.0),
                    itemCount: _switches!.length,
                    itemBuilder: (context, index) {
                      final switchModel = _switches![index];
                      return SwitchCard(switchModel: switchModel);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await context.push(AppRoutes.addSwitch);
          // Reload switches if a switch was successfully added
          if (result == true && mounted) {
            _loadSwitches();
          }
        },
        label: Text('Add Switch'),
        icon: Icon(Icons.add),
      ),
    );
  }
}
