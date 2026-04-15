import 'package:flutter/material.dart';
import 'screens/passenger_rides_screen.dart';

// Import the existing DriverRidePage from main.dart
// For now, we'll create a wrapper that includes both driver and passenger modes

class CholoHomePage extends StatefulWidget {
  const CholoHomePage({super.key});

  @override
  State<CholoHomePage> createState() => _CholoHomePageState();
}

class _CholoHomePageState extends State<CholoHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cholo'),
        centerTitle: true,
        Bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.directions_car), text: 'Driver'),
            Tab(icon: Icon(Icons.person), text: 'Passenger'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Driver mode - placeholder, will be imported from main.dart
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.directions_car, size: 64, color: Colors.green[300]),
                const SizedBox(height: 16),
                const Text('Driver Mode'),
                const SizedBox(height: 8),
                Text(
                  'Replace this with DriverRidePage',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          // Passenger mode
          const PassengerRidesScreen(),
        ],
      ),
    );
  }
}
