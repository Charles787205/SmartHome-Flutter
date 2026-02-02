import 'package:flutter/material.dart';
import 'package:smart_home/state/switch_state.dart';
import 'package:provider/provider.dart';
import 'package:smart_home/models/switch_model.dart';

class SwitchCard extends StatefulWidget {
  final SwitchModel switchModel;
  const SwitchCard({required this.switchModel, super.key});

  @override
  State<SwitchCard> createState() => _SwitchCardState();
}

class _SwitchCardState extends State<SwitchCard> {
  late bool _isOn;

  @override
  void initState() {
    super.initState();
    _isOn = widget.switchModel.isOn;
  }

  void _showEditDialog(BuildContext context, SwitchState state) {
    final nameController = TextEditingController(text: widget.switchModel.name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Switch Name'),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: 'Switch Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final success = await state.updateSwitchName(
                  widget.switchModel,
                  nameController.text,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Switch name updated! Restart device to apply changes.'
                            : 'Failed to update switch name',
                      ),
                    ),
                  );
                }
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, SwitchState state) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Switch'),
        content: Text(
          'Are you sure you want to delete "${widget.switchModel.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final success = await state.deleteSwitch(widget.switchModel);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Switch deleted! Restart device to apply changes.'
                          : 'Failed to delete switch',
                    ),
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<SwitchState>();

    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(
          _isOn ? Icons.lightbulb : Icons.lightbulb_outline,
          size: 40,
          color: _isOn ? Colors.amber : Colors.grey,
        ),
        title: Text(
          widget.switchModel.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text('Pin: ${widget.switchModel.pin}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: _isOn,
              onChanged: (value) {
                // Optimistically update UI
                setState(() {
                  _isOn = value;
                });

                // Make API call in background
                widget.switchModel.isOn = value;
                state.toggleSwitch(widget.switchModel).then((success) {
                  if (!success && mounted) {
                    // Revert on failure
                    setState(() {
                      _isOn = !value;
                    });
                    widget.switchModel.isOn = !value;
                  }
                });
              },
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditDialog(context, state);
                } else if (value == 'delete') {
                  _showDeleteDialog(context, state);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Edit Name'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
