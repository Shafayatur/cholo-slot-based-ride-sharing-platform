import 'package:flutter/material.dart';
import '../services/payment_api_service.dart';
import 'payment_confirmation_screen.dart';

/// PaymentScreen
/// Displays payment details and allows passenger to process mock payment
class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic> booking;
  final int rideId;
  final double fare;
  final Map<String, dynamic> ride;

  const PaymentScreen({
    super.key,
    required this.booking,
    required this.rideId,
    required this.fare,
    required this.ride,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedPaymentMethod = 'MOCK';
  bool isProcessing = false;
  String? errorMessage;

  final List<Map<String, String>> paymentMethods = [
    {
      'id': 'MOCK',
      'name': 'Mock Payment (Test)',
      'icon': '💳',
      'description': 'For testing - will simulate payment',
    },
    {
      'id': 'CARD',
      'name': 'Credit/Debit Card',
      'icon': '💳',
      'description': 'Coming soon',
    },
    {'id': 'UPI', 'name': 'UPI', 'icon': '📱', 'description': 'Coming soon'},
  ];

  Future<void> _processPayment() async {
    setState(() {
      isProcessing = true;
      errorMessage = null;
    });

    try {
      final result = await PaymentApiService.processPayment(
        bookingId: widget.booking['id'],
        rideId: widget.rideId,
        amount: widget.fare,
        paymentMethod: selectedPaymentMethod,
      );

      setState(() {
        isProcessing = false;
      });

      // Navigate to confirmation screen
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PaymentConfirmationScreen(
              paymentResult: result,
              booking: widget.booking,
              ride: widget.ride,
              fare: widget.fare,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString().replaceAll('Exception: ', '');
        isProcessing = false;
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
      appBar: AppBar(title: const Text('Payment'), centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Amount to pay
            _buildAmountCard(),

            // Ride details
            _buildRideInfoCard(),

            // Payment method selection
            _buildPaymentMethodsSection(),

            // Security info
            _buildSecurityInfo(),

            // Action buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: isProcessing || selectedPaymentMethod != 'MOCK'
                        ? null
                        : _processPayment,
                    icon: isProcessing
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
                        : const Icon(Icons.payment),
                    label: Text(
                      isProcessing
                          ? 'Processing Payment...'
                          : 'Pay Rs ${widget.fare.toStringAsFixed(2)}',
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: isProcessing
                        ? null
                        : () => Navigator.pop(context),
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

  Widget _buildAmountCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green[400]!, Colors.green[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Amount to Pay',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Rs ${widget.fare.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Booking ID: #${widget.booking['id']}',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildRideInfoCard() {
    // Handle driver data - could be string or object
    String driverName = 'Unknown Driver';
    final driver = widget.ride['driver'];
    if (driver is Map) {
      driverName = driver['name'] ?? 'Unknown Driver';
    } else if (driver is String) {
      driverName = driver;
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
            _detailRow(
              'Distance',
              '${widget.booking['distanceTraveledKm'] ?? 0} km',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Method',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...paymentMethods.map((method) {
            final isSelected = selectedPaymentMethod == method['id'];
            final isAvailable = method['id'] == 'MOCK';

            return GestureDetector(
              onTap: isAvailable
                  ? () {
                      setState(() {
                        selectedPaymentMethod = method['id']!;
                      });
                    }
                  : null,
              child: Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: isSelected ? Colors.green[50] : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: isSelected ? Colors.green : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Radio<String>(
                        value: method['id']!,
                        groupValue: selectedPaymentMethod,
                        onChanged: isAvailable
                            ? (value) {
                                if (value != null) {
                                  setState(() {
                                    selectedPaymentMethod = value;
                                  });
                                }
                              }
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        method['icon']!,
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              method['name']!,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              method['description']!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isAvailable)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Soon',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildSecurityInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock, size: 20, color: Colors.blue[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Secure Transaction',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your payment information is encrypted and secure. Mock payments are for testing only.',
                    style: TextStyle(fontSize: 12, color: Colors.blue[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
