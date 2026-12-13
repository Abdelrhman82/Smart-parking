// Safety module: gas sensor, DHT11 and buzzer
// Student: ____________
import 'package:flutter/material.dart';

import '../models/device_data.dart';
import '../services/device_service.dart';
import '../widgets/common_widgets.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key, required this.module, required this.online, required this.service});

  final SafetyModule module;
  final bool online;
  final DeviceService service;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      SectionCard(title: 'Sensors', online: online, children: [
        Reading(icon: Icons.thermostat, label: 'Temperature', value: '${module.temperature?.toStringAsFixed(1) ?? '--'} °C'),
        Reading(icon: Icons.water_drop, label: 'Humidity', value: '${module.humidity?.round() ?? '--'} %'),
        Reading(icon: Icons.gas_meter, label: 'Gas', value: module.gas ? 'DETECTED' : 'Normal'),
        Reading(icon: Icons.volume_up, label: 'Buzzer', value: module.buzzerOn ? 'On' : 'Off'),
      ]),
      SectionCard(title: 'Buzzer control', children: [
        CommandSelector(
          value: module.command('buzzer'),
          options: const ['AUTO', 'ON', 'OFF'],
          enabled: online,
          onChanged: (v) => runSave(context, service.sendCommand('safety_module', 'buzzer', v)),
        ),
        const SizedBox(height: 8),
        const Text('OFF does not silence the gas alarm.'),
      ]),
      SectionCard(title: 'Automation', children: [
        ThresholdSlider(
          label: 'High temperature alarm above',
          unit: '°C',
          value: module.tempLimit,
          min: 15,
          max: 60,
          divisions: 45,
          onSave: (v) => service.saveSetting('safety_module', 'tempLimit', v),
        ),
      ]),
    ]);
  }
}
