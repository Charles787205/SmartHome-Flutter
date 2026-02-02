import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_home/state/switch_state.dart';
import 'package:smart_home/state/device_state.dart';
import 'package:smart_home/models/switch_model.dart';

class AddSwitchPage extends StatefulWidget {
  const AddSwitchPage({super.key});

  @override
  State<AddSwitchPage> createState() => _AddSwitchPageState();
}

class _AddSwitchPageState extends State<AddSwitchPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _pinController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final switchState = context.watch<SwitchState>();
    final deviceState = context.watch<DeviceState>();
    final selectedDevice = deviceState.selectedDevice;

    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Switch'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (selectedDevice != null)
                Card(
                  elevation: 2,
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.devices,
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Device: ${selectedDevice.name}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (selectedDevice == null)
                Card(
                  elevation: 2,
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No device selected. Please select a device first.',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: 20),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Switch Name',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.label_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a name';
                      }
                      return null;
                    },
                    controller: _nameController,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Pin Number',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.pin),
                      hintText: 'e.g., 2, 4, 5',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a pin number';
                      }
                      return null;
                    },
                    controller: _pinController,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ),
              SizedBox(height: 40),

              FilledButton.icon(
                onPressed: selectedDevice == null
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          SwitchModel newSwitch = SwitchModel(
                            name: _nameController.text,
                            pin: int.parse(_pinController.text),
                            device: selectedDevice,
                          );
                          final success = await switchState.addSwitch(
                            newSwitch,
                          );

                          // Check if widget is still mounted before using context
                          if (!mounted) return;

                          if (success) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Switch added! Restart device to apply changes.',
                                ),
                              ),
                            );
                            Navigator.pop(
                              this.context,
                              true,
                            ); // Pass true to indicate success
                          } else {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(content: Text('Failed to add switch')),
                            );
                          }
                        }
                      },
                icon: Icon(Icons.add),
                label: Text('Add Switch'),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
