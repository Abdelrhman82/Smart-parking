// Data models that match the Firebase tree under /devices
// Student: ____________

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.map((key, value) => MapEntry(key.toString(), value)) : <String, dynamic>{};
double? _num(Object? v) => v is num ? v.toDouble() : null;
bool _flag(Object? v) => v == true;

/// Fields shared by every module
class Module {
  Module(Object? raw) : _data = _map(raw);
  final Map<String, dynamic> _data;

  Map<String, dynamic> section(String name) => _map(_data[name]);
  int? get lastSeen => _num(section('status')['lastSeen'])?.toInt();
  String command(String name) => section('commands')[name]?.toString() ?? 'AUTO';
}

class GateModule extends Module {
  GateModule(super.raw);
  bool get ir1 => _flag(section('sensors')['ir1']);
  bool get ir2 => _flag(section('sensors')['ir2']);
  bool get gateOpen => _flag(section('actuators')['gateOpen']);
  double get holdSec => _num(section('settings')['holdSec']) ?? 3;
}

class LightModule extends Module {
  LightModule(super.raw);
  double? get light => _num(section('sensors')['light']);
  bool get dark => _flag(section('sensors')['dark']);
  bool get ledOn => _flag(section('actuators')['ledOn']);
  double get darkLevel => _num(section('settings')['darkLevel']) ?? 2000;
}

class SafetyModule extends Module {
  SafetyModule(super.raw);
  bool get dhtOk => _flag(section('sensors')['dhtOk']);
  double? get temperature => _num(section('sensors')['temperature']);
  double? get humidity => _num(section('sensors')['humidity']);
  bool get gas => _flag(section('alerts')['gas']);
  bool get highTemp => _flag(section('alerts')['highTemp']);
  bool get buzzerOn => _flag(section('actuators')['buzzerOn']);
  double get tempLimit => _num(section('settings')['tempLimit']) ?? 35;
}

class ParkingModule extends Module {
  ParkingModule(super.raw);
  double? distance(int slot) => _num(section('sensors')['distance$slot']);
  bool occupied(int slot) => _flag(section('sensors')['slot${slot}Occupied']);
  bool collision(int slot) => _flag(section('alerts')['collision$slot']);
  int? get freeSlots => _num(section('sensors')['freeSlots'])?.toInt();
  double get occupiedCm => _num(section('settings')['occupiedCm']) ?? 20;
  double get warnCm => _num(section('settings')['warnCm']) ?? 15;
  double get stopCm => _num(section('settings')['stopCm']) ?? 5;
}

class DeviceData {
  DeviceData(Object? raw)
      : gate = GateModule(_map(raw)['gate_module']),
        light = LightModule(_map(raw)['light_module']),
        safety = SafetyModule(_map(raw)['safety_module']),
        parking = ParkingModule(_map(raw)['parking_module']);

  final GateModule gate;
  final LightModule light;
  final SafetyModule safety;
  final ParkingModule parking;
}
