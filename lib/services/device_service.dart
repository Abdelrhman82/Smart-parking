// All Realtime Database logic
// Student: ____________
import 'package:firebase_database/firebase_database.dart';

import '../models/device_data.dart';

class DeviceService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  static const offlineAfterMs = 15000;

  /// Live data. Emits null while the database has no devices yet.
  Stream<DeviceData?> watchDevices() => _db.ref('devices').onValue.map(
      (event) => event.snapshot.value == null ? null : DeviceData(event.snapshot.value));

  /// True while the phone is connected to Firebase
  Stream<bool> watchConnection() =>
      _db.ref('.info/connected').onValue.map((event) => event.snapshot.value == true);

  /// Difference between server time and phone time, in milliseconds
  Stream<int> watchTimeOffset() => _db
      .ref('.info/serverTimeOffset')
      .onValue
      .map((event) => (event.snapshot.value as num?)?.toInt() ?? 0);

  bool isOnline(Module module, int offset) {
    final seen = module.lastSeen;
    if (seen == null) return false;
    return DateTime.now().millisecondsSinceEpoch + offset - seen < offlineAfterMs;
  }

  Future<void> sendCommand(String module, String name, String value) =>
      _db.ref('devices/$module/commands/$name').set(value);

  Future<void> saveSetting(String module, String name, num value) =>
      _db.ref('devices/$module/settings/$name').set(value);
}
