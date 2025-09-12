import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'dart:typed_data';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isOff = false;
  BluetoothConnection? connection;
  bool isConnecting = false;
  bool isConnected = false;

  // 👇 apna ESP32 ka MAC address
  final String esp32MacAddress = "44:1D:64:FB:75:A2";

  @override
  void initState() {
    super.initState();
    _connectToESP32();
  }

  Future<void> _connectToESP32() async {
    setState(() {
      isConnecting = true;
      isConnected = false;
    });

    try {
      connection = await BluetoothConnection.toAddress(esp32MacAddress);
      setState(() {
        isConnected = true;
        isConnecting = false;
      });
      print("✅ Connected to ESP32!");
    } catch (e) {
      setState(() {
        isConnected = false;
        isConnecting = false;
      });
      print("⚠️ Cannot connect: $e");
    }
  }

  void _sendData(String data) {
    if (connection != null && connection!.isConnected) {
      connection!.output.add(Uint8List.fromList(data.codeUnits));
      connection!.output.allSent;
      print("📡 Sent: $data");
    } else {
      print("⚠️ Not connected to ESP32");
    }
  }

  @override
  void dispose() {
    connection?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      body: SafeArea(
        child: Column(
          children: [
            // 🔝 Header Row (Back, Title, Refresh)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.arrow_back, color: Colors.green, size: 28),
                  Column(
                    children: [
                      const Text(
                        "ParkinX",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        isConnecting
                            ? "🔄 Connecting..."
                            : (isConnected
                                  ? "🟢 Connected"
                                  : "🔴 Not Connected"),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.refresh,
                      color: Colors.green,
                      size: 28,
                    ),
                    onPressed: _connectToESP32,
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Avatar
            const CircleAvatar(
              radius: 85,
              backgroundColor: Color(0xFFD4D0F8),
              child: CircleAvatar(
                radius: 80,
                backgroundImage: AssetImage("assets/img/spoooderman.png"),
              ),
            ),

            const SizedBox(height: 80),

            // Toggle Button
            GestureDetector(
              onTap: () {
                if (!isConnected) {
                  print("⚠️ Cannot send, not connected!");
                  return;
                }
                setState(() {
                  isOff = !isOff;
                });

                if (isOff) {
                  _sendData("1"); // Send ON
                } else {
                  _sendData("0"); // Send OFF
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 180,
                height: 80,
                decoration: BoxDecoration(
                  color: isOff ? const Color(0xFF8657E7) : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        isOff ? "OFF" : "ON",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isOff
                              ? Colors.white.withOpacity(0.8)
                              : Colors.black54,
                        ),
                      ),
                    ),
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                      alignment: isOff
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.all(7),
                        width: 66,
                        height: 66,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black26, blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
