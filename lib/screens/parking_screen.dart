// Parking module: ultrasonic sensors and slots
// Student: ____________
import 'package:flutter/material.dart';

import '../models/device_data.dart';
import '../services/device_service.dart';
import '../widgets/common_widgets.dart';

class ParkingScreen extends StatelessWidget {
  const ParkingScreen({super.key, required this.module, required this.online, required this.service});

  final ParkingModule module;
  final bool online;
  final DeviceService service;

  Widget _slot(int n) {
    final d = module.distance(n);
    return SectionCard(title: 'Slot $n', children: [
      Reading(icon: Icons.directions_car, label: 'State', value: module.occupied(n) ? 'Occupied' : 'Free'),
      Reading(icon: Icons.straighten, label: 'Distance', value: d == null || d < 0 ? '--' : '${d.round()} cm'),
    ]);
  }

  Widget _slider(String label, String key, double value, double min, double max) => ThresholdSlider(
        label: label,
        unit: 'cm',
        value: value,
        min: min,
        max: max,
        divisions: (max - min).round(),
        onSave: (v) => service.saveSetting('parking_module', key, v),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      SectionCard(title: 'Garage', online: online, children: [
        Reading(icon: Icons.local_parking, label: 'Free slots', value: '${module.freeSlots ?? '--'} / 2'),
      ]),
      _slot(1),
      _slot(2),
      SectionCard(title: 'Automation', children: [
        _slider('Slot occupied below', 'occupiedCm', module.occupiedCm, 5, 60),
        _slider('Warning beeps below', 'warnCm', module.warnCm, 5, 40),
        _slider('Continuous beep below', 'stopCm', module.stopCm, 2, 15),
      ]),
    ]);
  }
}
