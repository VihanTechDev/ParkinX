import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:telephony/telephony.dart';

class SOSScreen extends StatefulWidget {
  const SOSScreen({super.key});

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen> {
  final Telephony telephony = Telephony.instance;
  String? _location;
  final String _emergencyNumber = "9999999999"; // change this according to like what the user chooses

  Future<void> _sendSOS() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.deniedForever) return;

    Position pos = await Geolocator.getCurrentPosition();
    String loc =
        "🚨 SOS! I need help. My current location: https://maps.google.com/?q=${pos.latitude},${pos.longitude}";

    await telephony.sendSms(
      to: _emergencyNumber,
      message: loc,
    );

    setState(() => _location = loc);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("🚨 SOS message sent successfully!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SOS Alert")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Send SOS to emergency contact"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _sendSOS,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text("SEND SOS", style: TextStyle(fontSize: 18)),
            ),
            if (_location != null)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(_location!,
                    style: const TextStyle(fontSize: 14, color: Colors.grey)),
              ),
          ],
        ),
      ),
    );
  }
}
