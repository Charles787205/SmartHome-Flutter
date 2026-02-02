import 'package:multicast_dns/multicast_dns.dart';
import 'package:smart_home/models/device_model.dart';

// Keep track of current client to ensure only one discovery at a time
MDnsClient? _currentClient;

Future<List<Device>> discoverESP32() async {
  // Stop any existing client first
  if (_currentClient != null) {
    _currentClient!.stop();
    _currentClient = null;
  }

  // Create a fresh client for new discovery
  _currentClient = MDnsClient();
  await _currentClient!.start();

  Map<String, Device> devicesMap = {}; // Use map to prevent duplicates
  // Look for your ESP32 service type
  const String serviceType = '_smarthome._tcp.local';

  await for (final PtrResourceRecord ptr
      in _currentClient!.lookup<PtrResourceRecord>(
        ResourceRecordQuery.serverPointer(serviceType),
      )) {
    String name = "";
    String? url;
    int? port;

    // Get SRV record (hostname + port)
    await for (final SrvResourceRecord srv
        in _currentClient!.lookup<SrvResourceRecord>(
          ResourceRecordQuery.service(ptr.domainName),
        )) {
      print('Host: ${srv.target}, Port: ${srv.port}');
      url = srv.target;
      port = srv.port;
    }

    // Get TXT record (metadata)
    await for (final TxtResourceRecord txt
        in _currentClient!.lookup<TxtResourceRecord>(
          ResourceRecordQuery.text(ptr.domainName),
        )) {
      print('TXT: ${txt.text}');
      // Parse the TXT record - format is "key=value"
      final txtValue = txt.text;
      if (txtValue.contains('=')) {
        final parts = txtValue.split('=');
        if (parts.length >= 2) {
          final key = parts[0].trim();

          if (key.toLowerCase().replaceAll(' ', '') == 'devicename') {
            name = txtValue.substring(txtValue.indexOf('=') + 1).trim();
            print('Extracted device name: $name');
          }
        }
      }
    }

    if (name.isEmpty) {
      name = "Unknown Device";
    }

    // Use URL as unique key to prevent duplicates
    if (url != null) {
      devicesMap[url] = Device(name: name, url: url, port: port);
    }
  }

  return devicesMap.values.toList();
}
