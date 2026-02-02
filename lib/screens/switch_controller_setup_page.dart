import 'package:flutter/material.dart';
import 'package:smart_home/widgets/drawer.dart';
import 'package:smart_home/core/utils/mdns.dart';
import 'package:smart_home/state/device_state.dart';
import 'package:smart_home/models/device_model.dart';
import 'package:provider/provider.dart';

class SwitchControllerSetupPage extends StatefulWidget {
  const SwitchControllerSetupPage({super.key});

  @override
  State<SwitchControllerSetupPage> createState() =>
      _SwitchControllerSetupPageState();
}

class _SwitchControllerSetupPageState extends State<SwitchControllerSetupPage> {
  Future<List<Device>>? _devicesFuture;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  void _loadDevices() {
    final deviceState = context.read<DeviceState>();
    setState(() {
      _devicesFuture = deviceState.discoverDevices();
    });
  }

  void _showEditDialog(Device device) {
    final TextEditingController nameController = TextEditingController(
      text: device.name,
    );
    final deviceState = context.read<DeviceState>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Edit Controller'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Controller Name',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'IP: ${device.url ?? "N/A"}',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newName = nameController.text;
                if (newName.isEmpty) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(content: Text('Name cannot be empty')),
                  );
                  return;
                }

                Navigator.of(dialogContext).pop();

                // Show loading indicator
                scaffoldMessenger.showSnackBar(
                  SnackBar(content: Text('Updating controller name...')),
                );

                final success = await deviceState.setDeviceName(
                  device,
                  newName,
                );

                if (success) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text('Controller name updated successfully'),
                    ),
                  );
                  // Refresh the list to show updated name
                  _loadDevices();
                } else {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(content: Text('Failed to update controller name')),
                  );
                }
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = context.watch<DeviceState>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Switch Controller Setup'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadDevices),
        ],
      ),
      drawer: MyDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Discovered Controllers:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Expanded(
              child: FutureBuilder<List<Device>>(
                future: _devicesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    return ListView.builder(
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final device = snapshot.data![index];
                        return Card(
                          child: ListTile(
                            title: Text(device.name),
                            subtitle: Text(device.url ?? 'No IP'),
                            leading: Icon(
                              Icons.router,
                              color: Theme.of(context).primaryColor,
                            ),
                            trailing: Icon(Icons.edit),
                            onTap: () => _showEditDialog(device),
                          ),
                        );
                      },
                    );
                  } else {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.devices_other,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text('No controllers found'),
                          SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: _loadDevices,
                            icon: Icon(Icons.refresh),
                            label: Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
