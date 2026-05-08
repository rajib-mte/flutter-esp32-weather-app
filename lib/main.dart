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

  String weatherStatus = "Loading...";
  IconData weatherIcon = Icons.cloud;

  @override
  void initState() {
    super.initState();

    ref.onValue.listen((event) {

      final data = event.snapshot.value as Map?;

      if (data != null) {

        setState(() {

          humidity =
              double.tryParse(data['humidity'].toString()) ?? 0;

          temperature =
              double.tryParse(data['temperature'].toString()) ?? 0;

          // Weather Condition
          if (temperature >= 35) {
            weatherStatus = "Hot Weather";
            weatherIcon = Icons.wb_sunny;
          }
          else if (temperature <= 20) {
            weatherStatus = "Cold Weather";
            weatherIcon = Icons.ac_unit;
          }
          else {
            weatherStatus = "Normal Weather";
            weatherIcon = Icons.cloud;
          }
        });
      }
    });
  }

  Widget weatherCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 40, color: Colors.white),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        width: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1E3C72),
              Color(0xFF2A5298),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,

              children: [

                const SizedBox(height: 20),

                const Text(
                  "ESP32 Weather App",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                Icon(
                  weatherIcon,
                  size: 120,
                  color: Colors.white,
                ),

                const SizedBox(height: 10),

                Text(
                  weatherStatus,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 24,
                  ),
                ),

                const SizedBox(height: 40),

                weatherCard(
                  icon: Icons.thermostat,
                  title: "Temperature",
                  value: "$temperature °C",
                ),

                weatherCard(
                  icon: Icons.water_drop,
                  title: "Humidity",
                  value: "$humidity %",
                ),

                const Spacer(),

                const Text(
                  "Realtime Firebase Weather Monitoring",
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}