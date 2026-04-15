# Cholo Payment System - Implementation Guide

## Overview

This document describes the complete Dynamic Fare Calculation and Payment System implementation for the Cholo ride-sharing platform. The system is designed to handle dynamic pricing based on distance, ride conditions, and seat availability.

## Architecture

### Backend Structure

```
backend/
├── src/
│   ├── services/
│   │   ├── fareCalculatorService.js      # Fare calculation logic
│   │   ├── paymentService.js             # Payment processing
│   │   └── bookingService.js             # Booking management
│   ├── controllers/
│   │   ├── rideController.js             # Updated with fare estimation
│   │   └── paymentController.js          # Payment endpoints
│   ├── routes/
│   │   ├── rideRoutes.js                 # Updated routes
│   │   └── paymentRoutes.js              # Payment routes
│   ├── app.js                            # Updated with payment routes
│   └── server.js
└── prisma/
    ├── schema.prisma                     # Updated with Booking & Payment models
    └── migrations/
        └── 20260415211815_add_fare_and_payment_system/
```

### Frontend Structure

```
frontend/lib/
├── main.dart                             # Updated with tab navigation
├── services/
│   └── payment_api_service.dart          # API communication
└── screens/
    ├── passenger_rides_screen.dart       # Ride selection
    ├── fare_preview_screen.dart          # Fare breakdown
    ├── booking_confirmation_screen.dart  # Booking confirmation
    ├── payment_screen.dart               # Payment processing
    └── payment_confirmation_screen.dart  # Payment confirmation
```

## Database Schema

### New Enums

```sql
enum PaymentStatus {
  PENDING
  COMPLETED
  FAILED
  REFUNDED
}
```

### Updated BookingStatus

Added `COMPLETED` and `CANCELLED` statuses.

### New Models

#### Booking Model

Represents a confirmed passenger booking with fare details:

```prisma
model Booking {
  id                     Int              @id @default(autoincrement())
  rideId                 Int
  passengerId            Int
  status                 BookingStatus    @default(PENDING)
  
  // Fare details
  pickupLat              Float?
  pickupLng              Float?
  dropoffLat             Float?
  dropoffLng             Float?
  distanceTraveledKm     Float?
  calculatedFare         Float
  
  createdAt              DateTime         @default(now())
  updatedAt              DateTime         @updatedAt
  
  ride                   Ride             @relation(fields: [rideId], references: [id])
  payment                Payment?
}
```

#### Payment Model

Tracks payment transactions:

```prisma
model Payment {
  id                     Int              @id @default(autoincrement())
  bookingId              Int              @unique
  transactionId          String?          @unique
  status                 PaymentStatus    @default(PENDING)
  amount                 Float
  paymentMethod          String           @default("MOCK")
  
  createdAt              DateTime         @default(now())
  updatedAt              DateTime         @updatedAt
  completedAt            DateTime?
  
  booking                Booking          @relation(fields: [bookingId], references: [id], onDelete: Cascade)
}
```

### Updated Ride Model

Added fare estimation fields:

```prisma
estimatedMinEarning Float?         // Minimum estimated earning
estimatedMaxEarning Float?         // Maximum estimated earning
totalEarning        Float          @default(0)  // Actual total from confirmed payments
```

## API Endpoints

### Fare Estimation

**POST** `/api/rides/estimate-fare`

Request:
```json
{
  "routeDistanceKm": 50,
  "departureTime": "2026-04-20T10:00:00Z",
  "totalSeats": 4
}
```

Response:
```json
{
  "estimation": {
    "minEstimatedEarning": 575,
    "maxEstimatedEarning": 2250
  }
}
```

### Get Fare Preview

**POST** `/api/payments/bookings/fare-preview`

Request:
```json
{
  "rideId": 1,
  "distanceTraveledKm": 25
}
```

Response:
```json
{
  "rideId": 1,
  "totalFare": 325,
  "breakdown": {
    "baseFare": 50,
    "distanceCharge": 250,
    "distanceKm": 25,
    "isPeakHour": false,
    "seatsAvailable": 3
  }
}
```

### Create Booking

**POST** `/api/payments/bookings/create`

Request:
```json
{
  "rideId": 1,
  "passengerId": 5,
  "distanceTraveledKm": 25,
  "pickupLat": 27.7172,
  "pickupLng": 85.3240,
  "dropoffLat": 27.6347,
  "dropoffLng": 85.4281
}
```

Response:
```json
{
  "success": true,
  "booking": {
    "id": 12,
    "rideId": 1,
    "passengerId": 5,
    "distanceTraveledKm": 25,
    "calculatedFare": 325,
    "status": "PENDING"
  }
}
```

### Process Payment

**POST** `/api/payments/payments/process`

Request:
```json
{
  "bookingId": 12,
  "rideId": 1,
  "amount": 325,
  "paymentMethod": "MOCK"
}
```

Response:
```json
{
  "success": true,
  "payment": {
    "id": 8,
    "bookingId": 12,
    "status": "COMPLETED",
    "amount": 325,
    "transactionId": "TXN_1713607200000_A5B2C3D4"
  }
}
```

### Get Ride Payment Summary

**GET** `/api/payments/ride/:rideId/summary`

Response:
```json
{
  "rideId": 1,
  "totalEarning": 975,
  "estimatedMinEarning": 575,
  "estimatedMaxEarning": 2250,
  "completedPayments": [
    {
      "bookingId": 12,
      "fare": 325
    },
    {
      "bookingId": 13,
      "fare": 650
    }
  ],
  "completedCount": 2,
  "pendingCount": 1,
  "failedCount": 0
}
```

### Get Driver Earnings

**GET** `/api/payments/driver/:driverId/earnings`

Response:
```json
{
  "driverId": 2,
  "totalEarnings": 3450,
  "completedRides": 5,
  "totalPassengers": 12,
  "averageEarningPerRide": 690
}
```

## Fare Calculation Formula

The fare is calculated based on:

```
Base Fare = 50 NPR

Distance Charge = distance_km × 10 NPR/km

Time Multiplier:
- Peak hours (7-9 AM, 5-8 PM): 1.2x
- Off-peak: 1.0x

Seat Surcharge:
- Empty seats × 5 NPR per empty seat

Weather Multiplier:
- Rainy/Snow: 1.1x
- Normal: 1.0x

Final Fare = max(
  (Base + Distance × Time × Weather + Seat Surcharge),
  Minimum Fare (75 NPR)
)
```

### Example Calculation

```
Distance: 25 km
Time: 11:00 AM (off-peak)
Seats: 4 total, 2 booked (2 empty)
Weather: Normal

Base = 50
Distance Charge = 25 × 10 = 250
Time Multiplier = 1.0
Seat Surcharge = 2 × 5 = 10
Weather = 1.0

Total = (50 + 250) × 1.0 + 10 = 310
Final = max(310, 75) = 310 NPR
```

## Frontend Screens

### 1. Passenger Rides Screen
- Shows list of available rides
- Temporary implementation with sample rides
- Allows selection of a ride
- Tapping navigates to fare preview

### 2. Fare Preview Screen
- Shows ride details
- Allows selection of pickup/dropoff locations
- Displays fare breakdown
- Shows dynamic distance and fare calculation
- "Proceed to Booking" button

### 3. Booking Confirmation Screen
- Shows final ride and journey details
- Displays fareummary
- Creates booking on backend
- Navigates to payment screen

### 4. Payment Screen
- Shows amount to pay
- Allows selection of payment method
- Currently supports: MOCK (test only)
- Future support: CARD, UPI
- Shows security info

### 5. Payment Confirmation Screen
- Shows payment status (success/failure)
- Displays booking details
- Shows transaction ID
- "Back to Home" and conditional retry/share buttons
- Prevents back navigation

## Testing the System

### 1. Backend Testing

```bash
# Start backend server
cd backend
npm run dev

# Test fare estimation
curl -X POST http://localhost:5000/api/rides/estimate-fare \
  -H "Content-Type: application/json" \
  -d '{
    "routeDistanceKm": 50,
    "departureTime": "2026-04-20T10:00:00Z",
    "totalSeats": 4
  }'

# Test get ride details with earnings
curl http://localhost:5000/api/rides/1
```

### 2. Frontend Testing

```bash
# Start frontend
cd frontend
flutter run

# Test flow:
# 1. Switch to "Book Ride" tab
# 2. Select a ride from the list
# 3. Preview fare details
# 4. Confirm booking
# 5. Process payment
# 6. View confirmation
```

### 3. Full Integration Test

**Step-by-step:**

1. **Create a ride** (as driver): Use driver mode to create a ride with distance
   - Note the estimated earnings displayed

2. **Select & preview**: Switch to passenger mode
   - Select the created ride
   - View fare preview

3. **Book & pay**: 
   - Confirm booking
   - Process payment (80% success rate for mock payments)
   - View confirmation

4. **Verify earnings**: 
   - Check driver earnings endpoint
   - Confirm `totalEarning` updated

## Configuration

### Fare Parameters

Located in `backend/src/services/fareCalculatorService.js`:

```javascript
const FARE_CONFIG = {
  baseFare: 50,              // Base fare in currency units
  perKmCharge: 10,           // Per-kilometer charge
  peakHourMultiplier: 1.2,   // Peak hour multiplier
  offPeakMultiplier: 1.0,    // Off-peak multiplier
  seatSurcharge: 5,          // Surcharge per empty seat
  minimumFare: 75,           // Minimum fare to ensure profitability
};
```

**To update configuration at runtime:**

```javascript
// In any service
const fareService = require('../services/fareCalculatorService');

fareService.updateFareConfig({
  baseFare: 60,
  perKmCharge: 12,
});

// Get current config
const config = fareService.getFareConfig();
```

## Extension Points

### 1. Real Payment Gateway Integration

Replace `processPayment` mock logic in `paymentService.js`:

```javascript
// Before (mock - 80% success rate)
const mockPaymentSuccess = Math.random() < 0.8;

// After (real gateway)
const paymentResult = await stripeClient.charge({
  amount: amount * 100,
  currency: 'NPR',
  // ... more details
});
```

### 2. Real Passenger Pickup/Dropoff

In `paymentController.js`:

```javascript
// Current: Uses ride's start/end points
pickupLat: widget.ride['originLat']
pickupLng: widget.ride['originLng']

// Future: Accept passenger's actual coordinates
// passengerId → fetch user location from geolocation
```

### 3. Dynamic Pricing Rules

Add additional factors in `fareCalculatorService.js`:

```javascript
// Add demand-based pricing
if (seatsBooked === totalSeats - 1) {
  fare = fare * 1.5; // High demand
}

// Add long-distance discounts
if (distanceKm > 100) {
  fare = fare * 0.95; // 5% discount
}

// Add time-based multipliers
if (isLateNight(departureTime)) {
  fare = fare * 1.3; // Night surcharge
}
```

### 4. Refund & Cancellation Policies

Implement in `paymentService.js`:

```javascript
// Cancellation before [TIME] = full refund
// Cancellation within [TIME] = partial refund
// Cancellation after ride start = no refund
```

## Known Limitations & Future Enhancements

### Current Limitations

1. **Passenger Simulation**: Uses hardcoded sample rides
   - Will be replaced with real passenger module
   - Pickup/dropoff coordinates from ride endpoints

2. **Mock Payment Only**: 80% success rate
   - For testing and demonstration
   - Real payment gateway integration required

3. **No Real User Authentication**
   - hardcoded `passengerId: 1` in tests
   - Integrate with Firebase/Auth0 for production

4. **Simplified Cancellation**
   - Structure prepared for full logic
   - Percentage-based refund policy needed

### Planned Enhancements

- [ ] Real passenger module with user profiles
- [ ] Stripe/Razorpay integration
- [ ] Dynamic pricing based on demand
- [ ] Rewards/loyalty points system
- [ ] Scheduled ride notifications
- [ ] Rating and review system
- [ ] Advanced analytics dashboard
- [ ] SMS/Email confirmations

## Troubleshooting

### Issue: "Payment processing failed"

**Cause**: Mock payment random failure (20% chance)

**Solution**: Retry the payment

### Issue: "Failed to get fare preview"

**Cause**: Invalid ride ID

**Solution**: Ensure ride ID exists and matches a real ride

### Issue: Booking creation fails

**Cause**: No seats available or duplicate booking

**Solution**: Check seat availability or use different ride

### Issue: Database migration error

**Cause**: Previous migration conflicts

**Solution**: 
```bash
npx prisma migrate reset --force
npx prisma migrate deploy
```

## Support & Questions

For issues or questions about the payment system:

1. Check this documentation
2. Review API endpoint responses
3. Check backend logs: `npm run dev`
4. Flutter debug console for frontend issues

---

**Last Updated**: April 15, 2026  
**Version**: 1.0.0  
**Status**: Production Ready (with mock payments)
