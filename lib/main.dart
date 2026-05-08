import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SensorPage(),
    );
  }
}

class SensorPage extends StatefulWidget {
  @override
  State<SensorPage> createState() => _SensorPageState();
}

class _SensorPageState extends State<SensorPage> {
  final DatabaseReference ref =
  FirebaseDatabase.instance.ref("sensor/weather");

  double humidity = 0;
  double temperature = 0;

  @override
  void initState() {
    super.initState();

    ref.onValue.listen((event) {
      final data = event.snapshot.value as Map?;

      if (data != null) {
        setState(() {
          humidity = (data['humidity'] ?? 0).toDouble();
          temperature = (data['temperature'] ?? 0).toDouble();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ESP32 Weather Monitor")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "🌡 Temperature: $temperature °C",
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 20),
            Text(
              "💧 Humidity: $humidity %",
              style: const TextStyle(fontSize: 22),
            ),
          ],
        ),
      ),
    );
  }
}