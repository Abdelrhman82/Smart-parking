// Main screen: live data, navigation, alerts and connection state
// Student: ____________
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/device_data.dart';
import '../services/auth_service.dart';
import '../services/device_service.dart';
import '../services/notification_service.dart';
import '../widgets/common_widgets.dart';
import 'dashboard_screen.dart';
import 'gate_screen.dart';
import 'light_screen.dart';
import 'parking_screen.dart';
import 'safety_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.auth});
  final AuthService auth;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = DeviceService();
  final _notifications = NotificationService();
  late Stream<DeviceData?> _devices = _service.watchDevices();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  late final Timer _timer;
  bool _connected = true;
  int _offset = 0;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _subscriptions.add(_service.watchConnection().listen((v) => setState(() => _connected = v)));
    _subscriptions.add(_service.watchTimeOffset().listen((v) => setState(() => _offset = v)));
    // Rebuild regularly so a silent module turns "Offline"
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => setState(() {}));
    _notifications.start((text) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    });
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _timer.cancel();
    _notifications.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await _notifications.unsubscribe().timeout(const Duration(seconds: 3), onTimeout: () {});
    await widget.auth.signOut();
  }

  List<String> _alerts(DeviceData d) {
    final safety = _service.isOnline(d.safety, _offset);
    final parking = _service.isOnline(d.parking, _offset);
    return [
      if (safety && d.safety.gas) 'GAS DETECTED',
      if (safety && d.safety.highTemp) 'High temperature: ${d.safety.temperature?.toStringAsFixed(1) ?? '--'} °C',
      if (safety && !d.safety.dhtOk) 'Temperature sensor failure',
      for (final slot in [1, 2]) ...[
        if (parking && d.parking.collision(slot)) 'Slot $slot: car is close to the wall',
        if (parking && d.parking.distance(slot) == -1) 'Slot $slot: ultrasonic sensor failure',
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['Dashboard', 'Gate', 'Light', 'Safety', 'Parking'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tab]),
        actions: [
          IconButton(
              tooltip: 'Log out ${widget.auth.email}', icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: Column(children: [
        if (!_connected)
          const AlertBanner(icon: Icons.wifi_off, message: 'No connection. Data may be old.'),
        Expanded(
          child: StreamBuilder<DeviceData?>(
            stream: _devices,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return MessageView(
                  icon: Icons.error_outline,
                  text: 'Could not read data:\n${snapshot.error}',
                  onRetry: () => setState(() => _devices = _service.watchDevices()),
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data;
              if (data == null) {
                return const MessageView(
                    icon: Icons.sensors_off, text: 'No data yet. Power on the ESP32.');
              }
              bool online(Module m) => _connected && _service.isOnline(m, _offset);
              return Column(children: [
                for (final alert in _alerts(data)) AlertBanner(message: alert),
                Expanded(
                  child: IndexedStack(index: _tab, children: [
                    DashboardScreen(data: data, online: online, onOpen: (i) => setState(() => _tab = i)),
                    GateScreen(module: data.gate, online: online(data.gate), service: _service),
                    LightScreen(module: data.light, online: online(data.light), service: _service),
                    SafetyScreen(module: data.safety, online: online(data.safety), service: _service),
                    ParkingScreen(module: data.parking, online: online(data.parking), service: _service),
                  ]),
                ),
              ]);
            },
          ),
        ),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.door_sliding), label: 'Gate'),
          NavigationDestination(icon: Icon(Icons.lightbulb), label: 'Light'),
          NavigationDestination(icon: Icon(Icons.shield), label: 'Safety'),
          NavigationDestination(icon: Icon(Icons.local_parking), label: 'Parking'),
        ],
      ),
    );
  }
}
