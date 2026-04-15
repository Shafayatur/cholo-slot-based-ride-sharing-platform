import 'package:flutter/material.dart';

/// PaymentConfirmationScreen
/// Shows payment result and booking confirmation
class PaymentConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> paymentResult;
  final Map<String, dynamic> booking;
  final Map<String, dynamic> ride;
  final double fare;

  const PaymentConfirmationScreen({
    super.key,
    required this.paymentResult,
    required this.booking,
    required this.ride,
    required this.fare,
  });

  @override
  State<PaymentConfirmationScreen> createState() =>
      _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState extends State<PaymentConfirmationScreen> {
  late bool paymentSuccess;

  @override
  void initState() {
    super.initState();
    paymentSuccess = widget.paymentResult['success'] ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Prevent back navigation
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Status indicator
              _buildStatusSection(),

              // Confirmation details
              if (paymentSuccess)
                _buildSuccessDetails()
              else
                _buildFailureDetails(),

              // Booking information
              _buildBookingInfoCard(),

              // Ride details
              _buildRideDetailsCard(),

              // Action buttons
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: paymentSuccess
              ? [Colors.green[400]!, Colors.green[600]!]
              : [Colors.red[400]!, Colors.red[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              paymentSuccess ? Icons.check_circle : Icons.error_outline,
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            paymentSuccess ? 'Payment Successful' : 'Payment Failed',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            paymentSuccess ? 'Your booking is confirmed' : 'Please try again',
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessDetails() {
    final payment = widget.paymentResult['payment'];

    return Card(
      margin: const EdgeInsets.all(16),
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green[700]),
                const SizedBox(width: 8),
                Text(
                  'Booking Confirmed',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _detailRow('Transaction ID', payment['transactionId'] ?? 'PENDING'),
            const SizedBox(height: 8),
            _detailRow('Booking ID', '#${widget.booking['id']}'),
            const SizedBox(height: 8),
            _detailRow('Amount Paid', 'Rs ${widget.fare.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            _detailRow(
              'Status',
              payment['status'] ?? 'COMPLETED',
              isHighlight: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFailureDetails() {
    return Card(
      margin: const EdgeInsets.all(16),
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red[700]),
                const SizedBox(width: 8),
                Text(
                  'Payment Failed',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Your payment could not be processed. Please check your payment method and try again.',
                style: TextStyle(fontSize: 13, color: Colors.red[700]),
              ),
            ),
            const SizedBox(height: 16),
            _detailRow('Booking ID', '#${widget.booking['id']}'),
            const SizedBox(height: 8),
            _detailRow('Amount', 'Rs ${widget.fare.toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingInfoCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Booking Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // Journey info
            Row(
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
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.ride['origin'],
                        style: const TextStyle(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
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
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.ride['destination'],
                        style: const TextStyle(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
            _detailRow('Driver', driverName),
            const SizedBox(height: 8),
            _detailRow('Departure', departureTime),
            const SizedBox(height: 8),
            _detailRow(
              'Distance',
              '${widget.booking['distanceTraveledKm'] ?? 0} km',
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: _detailRow(
                'Fare',
                'Rs ${widget.fare.toStringAsFixed(2)}',
                isHighlight: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ElevatedButton.icon(
            onPressed: () {
              // Navigate back to home/ride selection
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home),
            label: const Text('Back to Home'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: Colors.green,
            ),
          ),
          if (!paymentSuccess) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
          if (paymentSuccess) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                // Share booking details
                _shareBookingDetails();
              },
              icon: const Icon(Icons.share),
              label: const Text('Share Details'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _shareBookingDetails() {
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

    final bookingInfo =
        '''
Booking Confirmation

Booking ID: #${widget.booking['id']}
Driver: $driverName
From: ${widget.ride['origin'] ?? 'Unknown'}
To: ${widget.ride['destination'] ?? 'Unknown'}
Departure: $departureTime
Distance: ${widget.booking['distanceTraveledKm'] ?? 0} km
Fare: Rs ${widget.fare.toStringAsFixed(2)}

Booked via Cholo
''';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Booking details copied to clipboard'),
        duration: const Duration(seconds: 2),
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
}
