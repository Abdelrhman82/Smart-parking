// Live dashboard for all modules
// Student: ____________
import 'package:flutter/material.dart';

import '../models/device_data.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.data, required this.online, required this.onOpen});

  final DeviceData data;
  final bool Function(Module) online;
  final ValueChanged<int> onOpen; // opens a module tab

  @override
  Widget build(BuildContext context) {
    final s = data.safety;
    return ListView(padding: const EdgeInsets.all(12), children: [
      SectionCard(title: 'Gate', online: online(data.gate), onTap: () => onOpen(1), children: [
        Reading(icon: Icons.door_sliding, label: 'Gate', value: data.gate.gateOpen ? 'Open' : 'Closed'),
      ]),
      SectionCard(title: 'Smart light', online: online(data.light), onTap: () => onOpen(2), children: [
        Reading(icon: Icons.wb_sunny, label: 'Light reading', value: data.light.light?.round().toString() ?? '--'),
        Reading(icon: Icons.lightbulb, label: 'LED', value: data.light.ledOn ? 'On' : 'Off'),
      ]),
      SectionCard(title: 'Safety', online: online(s), onTap: () => onOpen(3), children: [
        Reading(icon: Icons.thermostat, label: 'Temperature', value: '${s.temperature?.toStringAsFixed(1) ?? '--'} °C'),
        Reading(icon: Icons.water_drop, label: 'Humidity', value: '${s.humidity?.round() ?? '--'} %'),
        Reading(icon: Icons.gas_meter, label: 'Gas', value: s.gas ? 'DETECTED' : 'Normal'),
      ]),
      SectionCard(title: 'Parking', online: online(data.parking), onTap: () => onOpen(4), children: [
        Reading(icon: Icons.local_parking, label: 'Free slots', value: '${data.parking.freeSlots ?? '--'} / 2'),
      ]),
    ]);
  }
}
