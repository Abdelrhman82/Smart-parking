// Light module: LDR and LED
// Student: ____________
import 'package:flutter/material.dart';

import '../models/device_data.dart';
import '../services/device_service.dart';
import '../widgets/common_widgets.dart';

class LightScreen extends StatelessWidget {
  const LightScreen({super.key, required this.module, required this.online, required this.service});

  final LightModule module;
  final bool online;
  final DeviceService service;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      SectionCard(title: 'Sensors', online: online, children: [
        Reading(icon: Icons.wb_sunny, label: 'LDR reading (0-4095)', value: module.light?.round().toString() ?? '--'),
        Reading(icon: Icons.dark_mode, label: 'State', value: module.dark ? 'Dark' : 'Bright'),
        Reading(icon: Icons.lightbulb, label: 'LED', value: module.ledOn ? 'On' : 'Off'),
      ]),
      SectionCard(title: 'LED control', children: [
        CommandSelector(
          value: module.command('led'),
          options: const ['AUTO', 'ON', 'OFF'],
          enabled: online,
          onChanged: (v) => runSave(context, service.sendCommand('light_module', 'led', v)),
        ),
      ]),
      SectionCard(title: 'Automation', children: [
        ThresholdSlider(
          label: 'Darkness threshold',
          unit: '',
          value: module.darkLevel,
          min: 100,
          max: 4000,
          divisions: 78,
          onSave: (v) => service.saveSetting('light_module', 'darkLevel', v),
        ),
      ]),
    ]);
  }
}
