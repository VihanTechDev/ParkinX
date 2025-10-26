import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

class BluetoothService {
  BluetoothConnection? _connection;
  final String _espMac = "44:1D:64:FB:75:A2"; // apna esp 32 ka mac address
  bool isConnected = false;

  Function()? onTremorDetected;
  Function(int level)? onBatteryUpdate;

  Future<bool> connect() async {
    try {
      _connection = await BluetoothConnection.toAddress(_espMac);
      isConnected = true;
      _listen();
      return true;
    } catch (e) {
      isConnected = false;
      return false;
    }
  }

  void _listen() {
    _connection?.input?.listen((Uint8List data) {
      final msg = String.fromCharCodes(data).trim();
      if (msg.contains("TREMOR")) onTremorDetected?.call();
      if (msg.startsWith("BATTERY:")) {
        try {
          int level = int.parse(msg.split(":")[1]);
          onBatteryUpdate?.call(level);
        } catch (_) {}
      }
    }).onDone(() {
      isConnected = false;
    });
  }

  void sendCommand(String cmd) {
    if (isConnected) {
      _connection?.output.add(Uint8List.fromList(cmd.codeUnits));
      _connection?.output.allSent;
    }
  }

  void dispose() {
    _connection?.dispose();
  }
}
