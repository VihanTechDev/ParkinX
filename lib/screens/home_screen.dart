import 'package:flutter/material.dart';
import 'package:parkinx/screens/graph_screen.dart';
import 'package:parkinx/screens/sos_screen.dart';
import '../services/bluetooth_service.dart';
import '../services/tremor_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BluetoothService _btService = BluetoothService();
  bool vibrationOn = false;
  bool isConnecting = false;
  bool isConnected = false;
  int batteryLevel = 0;

  @override
  void initState() {
    super.initState();
    _connect();

    _btService.onTremorDetected = () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ Tremor Detected!"),
          backgroundColor: Colors.orange,
        ),
      );
      TremorData.addTremorPoint();
    };

    _btService.onBatteryUpdate = (level) {
      setState(() => batteryLevel = level);
    };
  }

  Future<void> _connect() async {
    setState(() {
      isConnecting = true;
      isConnected = false;
    });
    bool connected = await _btService.connect();
    setState(() {
      isConnected = connected;
      isConnecting = false;
    });
  }

  void _toggleVibration() {
    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Not connected to device")),
      );
      return;
    }
    setState(() => vibrationOn = !vibrationOn);
    _btService.sendCommand(vibrationOn ? "1" : "0");
  }

  @override
  void dispose() {
    _btService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String statusText = isConnecting
        ? "🔄 Connecting..."
        : (isConnected ? "🟢 Connected" : "🔴 Not Connected");

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.dehaze, color: Colors.green, size: 28),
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
                        "$statusText | 🔋 $batteryLevel%",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon:
                            const Icon(Icons.refresh, color: Colors.green, size: 28),
                        onPressed: _connect,
                      ),
                      IconButton(
                        icon:
                            const Icon(Icons.show_chart, color: Colors.blue, size: 28),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GraphScreen()),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.sos, color: Colors.red, size: 28),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SOSScreen()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            const CircleAvatar(
              radius: 85,
              backgroundColor: Color(0xFFD4D0F8),
              child: CircleAvatar(
                radius: 80,
                backgroundImage: AssetImage("assets/img/spoooderman.png"),
              ),
            ),
            const SizedBox(height: 80),
            GestureDetector(
              onTap: _toggleVibration,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 180,
                height: 80,
                decoration: BoxDecoration(
                  color: vibrationOn ? Colors.green : Colors.grey.shade300,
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
                    Align(
                      alignment: vibrationOn ? Alignment.centerLeft : Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          vibrationOn ? "ON" : "OFF",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: vibrationOn
                                ? Colors.white.withOpacity(0.9)
                                : Colors.black54,
                          ),
                        ),
                      ),
                    ),
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      alignment: vibrationOn ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.all(7),
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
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
