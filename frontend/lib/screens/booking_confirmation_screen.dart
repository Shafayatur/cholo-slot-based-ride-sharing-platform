import 'package:flutter/material.dart';
import '../services/payment_api_service.dart';
import 'payment_screen.dart';

/// BookingConfirmationScreen
/// Shows booking details and allows passenger to confirm and proceed to payment
class BookingConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> ride;
  final int passengerId;
  final double fare;
  final double distanceTraveledKm;
  final String pickupLocation;
  final String dropoffLocation;

  const BookingConfirmationScreen({
    super.key,
    required this.ride,
    required this.passengerId,
    required this.fare,
    required this.distanceTraveledKm,
    required this.pickupLocation,
    required this.dropoffLocation,
  });

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  bool isCreatingBooking = false;
  String? errorMessage;
  Map<String, dynamic>? createdBooking;

  Future<void> _createBooking() async {
    setState(() {
      isCreatingBooking = true;
      errorMessage = null;
    });

    try {
      final booking = await PaymentApiService.createBooking(
        rideId: widget.ride['id'],
        passengerId: widget.passengerId,
        distanceTraveledKm: widget.distanceTraveledKm,
        pickupLat: widget.ride['originLat'] ?? 0,
        pickupLng: widget.ride['originLng'] ?? 0,
        dropoffLat: widget.ride['destinationLat'] ?? 0,
        dropoffLng: widget.ride['destinationLng'] ?? 0,
      );

      setState(() {
        createdBooking = booking['booking'];
        isCreatingBooking = false;
      });

      // Navigate to payment screen
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PaymentScreen(
              booking: createdBooking!,
              rideId: widget.ride['id'],
              fare: widget.fare,
              ride: widget.ride,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString().replaceAll('Exception: ', '');
        isCreatingBooking = false;
      });

      // Show error snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage!), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking'), centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Ride details
            _buildRideDetailsCard(),

            // Passenger journey details
            _buildJourneyDetailsCard(),

            // Fare summary
            _buildFareSummaryCard(),

            // Terms checkbox (optional)
            _buildTermsCheckbox(),

            // Action buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: isCreatingBooking ? null : _createBooking,
                    icon: isCreatingBooking
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(Icons.check_circle),
                    label: Text(
                      isCreatingBooking
                          ? 'Creating Booking...'
                          : 'Confirm & Pay',
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: isCreatingBooking
                        ? null
                        : () => Navigator.pop(context),
                    child: const Text('Change Selections'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRideDetailsCard() {
    // Handle driver data - could be string or object
    String driverName = 'Unknown Driver';
    final driver = widget.ride['driver'];
    if (driver is Map) {
      driverName = driver['name'] ?? 'Unknown Driver';
    } else if (driver is String) {
      driverName = driver;
    }

    // Format departure time
    String departureTime = widget.ride['departureTime'] ?? '';
    if (departureTime.isNotEmpty && departureTime.contains('T')) {
      // Parse ISO datetime: "2024-04-16T10:00:00.000Z"
      try {
        final dateTime = DateTime.parse(departureTime);
        departureTime =
            '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour >= 12 ? 'PM' : 'AM'}';
      } catch (e) {
        // Keep original if parsing fails
      }
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ride Information',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _infoRow('Driver', driverName),
            const SizedBox(height: 8),
            _infoRow('Departure', departureTime),
            const SizedBox(height: 8),
            _infoRow(
              'Full Route Distance',
              '${widget.ride['routeDistanceKm'] ?? 0} km',
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: _infoRow(
                'Your Distance',
                '${widget.distanceTraveledKm.toStringAsFixed(1)} km',
                isHighlight: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJourneyDetailsCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Journey',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Pickup
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.location_on, color: Colors.green[700]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pickup',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.pickupLocation,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Divider line
            Container(
              margin: const EdgeInsets.only(left: 20),
              height: 30,
              width: 2,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            // Dropoff
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.location_on, color: Colors.red[700]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dropoff',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.dropoffLocation,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFareSummaryCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fare Summary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Base Fare', style: TextStyle(fontSize: 14)),
                Text(
                  'Rs 50',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Distance Charge', style: TextStyle(fontSize: 14)),
                Text(
                  'Rs ${(widget.distanceTraveledKm * 10).toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text(
                  'Rs ${widget.fare.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.info, color: Colors.blue[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'By confirming, you agree to the terms and conditions and the calculated fare.',
                style: TextStyle(fontSize: 12, color: Colors.blue[700]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isHighlight ? FontWeight.w600 : FontWeight.w500,
            color: isHighlight ? Colors.green : Colors.black87,
          ),
        ),
      ],
    );
  }
}
