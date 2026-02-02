import 'device_model.dart';

class SwitchModel {
  final String? id;
  final int? pin;

  bool isOn;

  final String name;

  final Device? device;

  SwitchModel({
    this.id,
    this.pin,
    this.isOn = false,
    this.device,
    required this.name,
  });

  factory SwitchModel.fromJson(Map<String, dynamic> json) {
    return SwitchModel(
      pin: json['pin'] as int?,
      isOn: json['state'] as bool? ?? false,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'pin': pin, 'isOn': isOn, 'name': name};
  }
}
