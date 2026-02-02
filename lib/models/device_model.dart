import 'switch_model.dart';

class Device {
  String name;
  String? url;
  int? port;

  List<SwitchModel> switches = [];
  Device({required this.name, this.url, this.port});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Device && runtimeType == other.runtimeType && url == other.url;

  @override
  int get hashCode => url.hashCode;
}
