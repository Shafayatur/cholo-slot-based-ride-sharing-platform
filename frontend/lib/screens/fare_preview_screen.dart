import 'package:flutter/material.dart';
import '../services/payment_api_service.dart';
import 'booking_confirmation_screen.dart';

/// FarePreviewScreen
/// Shows fare breakdown and allows passenger to proceed with booking
class FarePreviewScreen extends StatefulWidget {
  final Map<String, dynamic> ride;
  final int passengerId;
  final double? distanceTraveledKm;

  const FarePreviewScreen({
    super.key,
    required this.ride,
    required this.passengerId,
    this.distanceTraveledKm,
  });

  @override
  State<FarePreviewScreen> createState() => _FarePreviewScreenState();
}

class _FarePreviewScreenState extends State<FarePreviewScreen> {
  Map<String, dynamic>? farePreview;
  bool isLoading = true;
  String? errorMessage;

  // For distance calculation - passenger selects pickup/dropoff
  double? selectedDistance;
  final TextEditingController pickupController = TextEditingController();
  final TextEditingController dropoffController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // If distance provided, load fare preview immediately
    if (widget.distanceTraveledKm != null) {
      _loadFarePreview(widget.distanceTraveledKm!);
    } else {
      // Otherwise, set distance to full route (default to 0 if null)
      selectedDistance = widget.ride['routeDistanceKm'] ?? 0;
      _loadFarePreview(selectedDistance ?? 0);
    }
  }

  Future<void> _loadFarePreview(double distance) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final preview = await PaymentApiService.getFarePreview(
        rideId: widget.ride['id'],
        distanceTraveledKm: distance,
      );

      setState(() {
        farePreview = preview;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString().replaceAll('Exception: ', '');
        isLoading = false;
      });
    }
  }

  void _proceedToBooking() {
    if (farePreview == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BookingConfirmationScreen(
          ride: widget.ride,
          passengerId: widget.passengerId,
          fare: farePreview!['totalFare'] ?? 0,
          distanceTraveledKm:
              selectedDistance ?? widget.ride['routeDistanceKm'] ?? 0,
          pickupLocation: pickupController.text.isEmpty
              ? (widget.ride['origin'] ?? 'Unknown')
              : pickupController.text,
          dropoffLocation: dropoffController.text.isEmpty
              ? (widget.ride['destination'] ?? 'Unknown')
              : dropoffController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fare Preview'), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text('Error', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Ride details card
                  _buildRideDetailsCard(),

                  // Pickup/Dropoff selection
                  _buildPickupDropoffSection(),

                  // Fare breakdown card
                  if (farePreview != null) _buildFareBreakdownCard(),

                  // Action buttons
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _proceedToBooking,
                          icon: const Icon(Icons.card_travel),
                          label: const Text('Proceed to Booking'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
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
              'Ride Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _detailRow('Driver', driverName),
            const SizedBox(height: 8),
            _detailRow('From', widget.ride['origin'] ?? 'Unknown'),
            const SizedBox(height: 8),
            _detailRow('To', widget.ride['destination'] ?? 'Unknown'),
            const SizedBox(height: 8),
            _detailRow('Departure', departureTime),
            const SizedBox(height: 8),
            _detailRow(
              'Distance',
              '${widget.ride['routeDistanceKm'] ?? 0} km',
              isHighlight: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickupDropoffSection() {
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
            const SizedBox(height: 12),
            TextField(
              controller: pickupController,
              decoration: InputDecoration(
                labelText: 'Pickup Location',
                hintText: widget.ride['origin'],
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dropoffController,
              decoration: InputDecoration(
                labelText: 'Dropoff Location',
                hintText: widget.ride['destination'],
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, size: 20, color: Colors.blue[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Full route distance: ${widget.ride['routeDistanceKm'] ?? 0} km\nYour journey distance: ${selectedDistance?.toStringAsFixed(1) ?? widget.ride['routeDistanceKm'] ?? 0} km',
                      style: TextStyle(fontSize: 12, color: Colors.blue[700]),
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

  Widget _buildFareBreakdownCard() {
    final breakdown = farePreview!['breakdown'];
    final totalFare = farePreview!['totalFare'];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fare Breakdown',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _fareRow('Base Fare', 'Rs ${breakdown['baseFare']}'),
            const SizedBox(height: 8),
            _fareRow(
              'Distance Charge',
              'Rs ${(breakdown['distanceCharge'] as num).toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            if (breakdown['isPeakHour']) _fareRow('Peak Hour Charge', '+10%'),
            const Divider(height: 16),
            _fareRow('Total Fare', 'Rs $totalFare', isTotal: true),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Seats available: ${widget.ride['seats'] - widget.ride['seatsBooked']}/${widget.ride['seats']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green[700],
                        fontWeight: FontWeight.w500,
                      ),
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

  Widget _detailRow(String label, String value, {bool isHighlight = false}) {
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

  Widget _fareRow(String label, String amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 14 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? Colors.green[800] : Colors.grey[700],
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: isTotal ? 14 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? Colors.green[800] : Colors.grey[700],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    pickupController.dispose();
    dropoffController.dispose();
    super.dispose();
  }
}
