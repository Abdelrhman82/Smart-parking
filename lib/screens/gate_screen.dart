// Gate module: IR sensors and servo
// Student: ____________
import 'package:flutter/material.dart';

import '../models/device_data.dart';
import '../services/device_service.dart';
import '../widgets/common_widgets.dart';

class GateScreen extends StatelessWidget {
  const GateScreen({super.key, required this.module, required this.online, required this.service});

  final GateModule module;
  final bool online;
  final DeviceService service;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      SectionCard(title: 'Sensors', online: online, children: [
        Reading(icon: Icons.sensors, label: 'IR 1', value: module.ir1 ? 'Car' : 'Clear'),
        Reading(icon: Icons.sensors, label: 'IR 2', value: module.ir2 ? 'Car' : 'Clear'),
        Reading(icon: Icons.door_sliding, label: 'Gate', value: module.gateOpen ? 'Open' : 'Closed'),
      ]),
      SectionCard(title: 'Gate control', children: [
        CommandSelector(
          value: module.command('gate'),
          options: const ['AUTO', 'OPEN', 'CLOSE'],
          enabled: online,
          onChanged: (v) => runSave(context, service.sendCommand('gate_module', 'gate', v)),
        ),
      ]),
      SectionCard(title: 'Automation', children: [
        ThresholdSlider(
          label: 'Keep open after car leaves',
          unit: 's',
          value: module.holdSec,
          min: 1,
          max: 15,
          divisions: 14,
          onSave: (v) => service.saveSetting('gate_module', 'holdSec', v),
        ),
      ]),
    ]);
  }
}
