import 'package:http/http.dart' as http;
import 'dart:convert';

class PaymentApiService {
  static const String baseUrl = "http://10.0.2.2:5000/api";

  // Get all rides for passenger to select from (temp implementation)
  static Future<List<Map<String, dynamic>>> getAvailableRides() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/rides'));

      if (response.statusCode == 200) {
        // This is a temp workaround - in reality, would filter rides
        // For now, we'll return empty and let frontend show sample data
        return [];
      } else {
        throw Exception('Failed to load rides: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading rides: $e');
    }
  }

  // Get fare preview for a ride
  static Future<Map<String, dynamic>> getFarePreview({
    required int rideId,
    required double distanceTraveledKm,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payments/bookings/fare-preview'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'rideId': rideId,
          'distanceTraveledKm': distanceTraveledKm,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get fare preview: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting fare preview: $e');
    }
  }

  // Create a booking
  static Future<Map<String, dynamic>> createBooking({
    required int rideId,
    required int passengerId,
    required double distanceTraveledKm,
    double? pickupLat,
    double? pickupLng,
    double? dropoffLat,
    double? dropoffLng,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payments/bookings/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'rideId': rideId,
          'passengerId': passengerId,
          'distanceTraveledKm': distanceTraveledKm,
          'pickupLat': pickupLat,
          'pickupLng': pickupLng,
          'dropoffLat': dropoffLat,
          'dropoffLng': dropoffLng,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create booking: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating booking: $e');
    }
  }

  // Process payment
  static Future<Map<String, dynamic>> processPayment({
    required int bookingId,
    required int rideId,
    required double amount,
    String paymentMethod = 'MOCK',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payments/payments/process'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'bookingId': bookingId,
          'rideId': rideId,
          'amount': amount,
          'paymentMethod': paymentMethod,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to process payment: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error processing payment: $e');
    }
  }

  // Get booking details
  static Future<Map<String, dynamic>> getBooking(int bookingId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/payments/bookings/$bookingId'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get booking: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting booking: $e');
    }
  }

  // Get ride details
  static Future<Map<String, dynamic>> getRideDetails(int rideId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/rides/$rideId'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get ride details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting ride details: $e');
    }
  }
}
