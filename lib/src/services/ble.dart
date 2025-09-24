import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  final targetName = 'Naver Glasses';
  StreamSubscription? _scanSub;
  BluetoothDevice? device;

  Future<bool> ensureOn() async {
    if (await FlutterBluePlus.isSupported == false) return false;
    if (FlutterBluePlus.adapterStateNow != BluetoothAdapterState.on) {
      // user harus aktifkan manual; tampilkan UI
      return false;
    }
    return true;
  }

  Stream<List<ScanResult>> scan() async* {
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    yield* FlutterBluePlus.scanResults;
  }

  Future<void> stopScan() => FlutterBluePlus.stopScan();

  Future<void> connectTo(ScanResult r) async {
    device = r.device;
    await device!.connect(timeout: const Duration(seconds: 10));
  }

  Future<void> disconnect() async { await device?.disconnect(); device = null; }
}
