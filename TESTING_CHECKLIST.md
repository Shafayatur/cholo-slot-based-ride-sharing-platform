# Testing Checklist - Payment System

## Pre-Testing Checklist

- [ ] Backend dependencies installed: `npm install`
- [ ] Prisma schema validated: Schema is valid
- [ ] Database migrated: Latest migration applied
- [ ] Backend server running: `npm run dev`
- [ ] Frontend dependencies installed: `flutter pub get`
- [ ] No syntax errors in services/controllers

## Unit Testing

### Fare Calculator Service

- [ ] **Test**: Calculate passenger fare
  ```javascript
  const fare = calculatePassengerFare({
    distanceKm: 25,
    departureTime: new Date('2026-04-20T14:00:00'),
    seatsBooked: 1,
    totalSeats: 4
  });
  // Expected: ~325 NPR
  ```

- [ ] **Test**: Estimate fare range
  ```javascript
  const estimation = calculateFareEstimation({
    routeDistanceKm: 50,
    departureTime: new Date(),
    totalSeats: 4
  });
  // Expected: minEstimatedEarning: ~575, maxEstimatedEarning: ~2250
  ```

- [ ] **Test**: Peak hour detection
  - Morning (7 AM): 1.2x multiplier
  - Afternoon (2 PM): 1.0x multiplier
  - Evening (6 PM): 1.2x multiplier

### Payment Service

- [ ] **Test**: Process payment success
  - Creates Payment record with COMPLETED status
  - Updates Booking status to COMPLETED
  - Increments Ride totalEarning

- [ ] **Test**: Process payment failure
  - Creates Payment record with FAILED status
  - Booking remains PENDING
  - Ride totalEarning not updated

- [ ] **Test**: Get ride payment summary
  - Correctly counts completed/pending/failed payments
  - Calculates total earnings

### Booking Service

- [ ] **Test**: Create booking
  - Validates ride exists
  - Prevents duplicate bookings
  - Calculates fare correctly
  - Checks seat availability

- [ ] **Test**: Get fare preview
  - Returns accurate fare breakdown
  - Shows peak hour indicators
  - Seat availability correct

## API Endpoint Testing

### POST /api/rides (Enhanced)

**Test**: Create ride with fare estimation

```bash
curl -X POST http://localhost:5000/api/rides \
  -H "Content-Type: application/json" \
  -d '{
    "driverId": 1,
    "origin": "Kathmandu",
    "destination": "Pokhara",
    "originLat": 27.7172,
    "originLng": 85.3240,
    "destinationLat": 28.2096,
    "destinationLng": 83.9856,
    "routeDistanceKm": 200,
    "routeDurationMin": 250,
    "departureTime": "2026-04-20T14:00:00Z",
    "seats": 4
  }'
```

- [ ] Response includes `fareEstimation` object
- [ ] `estimatedMinEarning` and `estimatedMaxEarning` populated
- [ ] Ride created successfully

### POST /api/rides/estimate-fare (New)

**Test**: Get fare estimation without creating ride

```bash
curl -X POST http://localhost:5000/api/rides/estimate-fare \
  -H "Content-Type: application/json" \
  -d '{
    "routeDistanceKm": 50,
    "departureTime": "2026-04-20T10:00:00Z",
    "totalSeats": 4
  }'
```

- [ ] Returns estimation object
- [ ] Values are reasonable and positive
- [ ] Min is less than Max

### POST /api/payments/bookings/fare-preview (New)

**Test**: Get fare preview for specific distance

```bash
curl -X POST http://localhost:5000/api/payments/bookings/fare-preview \
  -H "Content-Type: application/json" \
  -d '{
    "rideId": 1,
    "distanceTraveledKm": 25
  }'
```

- [ ] Returns totalFare
- [ ] Breakdown includes baseFare, distanceCharge
- [ ] isPeakHour flag correct

### POST /api/payments/bookings/create (New)

**Test**: Create booking with fare calculation

```bash
curl -X POST http://localhost:5000/api/payments/bookings/create \
  -H "Content-Type: application/json" \
  -d '{
    "rideId": 1,
    "passengerId": 5,
    "distanceTraveledKm": 25,
    "pickupLat": 27.7172,
    "pickupLng": 85.3240,
    "dropoffLat": 27.6347,
    "dropoffLng": 85.4281
  }'
```

- [ ] Booking created with ID
- [ ] Status is PENDING
- [ ] calculatedFare populated correctly
- [ ] Returns booking object

### POST /api/payments/payments/process (New)

**Test**: Process payment

```bash
curl -X POST http://localhost:5000/api/payments/payments/process \
  -H "Content-Type: application/json" \
  -d '{
    "bookingId": 1,
    "rideId": 1,
    "amount": 325,
    "paymentMethod": "MOCK"
  }'
```

- [ ] Payment record created
- [ ] Status is COMPLETED or FAILED
- [ ] If successful: Booking status updated to COMPLETED
- [ ] If successful: transactionId generated
- [ ] If successful: Ride totalEarning incremented

### GET /api/rides/:id (Enhanced)

**Test**: Get ride with earnings stats

```bash
curl http://localhost:5000/api/rides/1
```

- [ ] Statistics object included
- [ ] totalBookings count correct
- [ ] totalEarnings calculated correctly
- [ ] seatsBooked and seatsAvailable correct

### GET /api/rides/driver/:driverId (New)

**Test**: Get all driver rides with stats

```bash
curl http://localhost:5000/api/rides/driver/1
```

- [ ] Returns array of rides
- [ ] Each ride has statistics object
- [ ] totalEarnings sum is correct

### GET /api/payments/ride/:rideId/summary (New)

**Test**: Get payment summary for ride

```bash
curl http://localhost:5000/api/payments/ride/1/summary
```

- [ ] completedPayments array with correct fares
- [ ] Counts match (completedCount, pendingCount, failedCount)
- [ ] totalEarning matches sum of fares

### GET /api/payments/driver/:driverId/earnings (New)

**Test**: Get driver earnings summary

```bash
curl http://localhost:5000/api/payments/driver/1/earnings
```

- [ ] totalEarnings calculated correctly
- [ ] completedRides count accurate
- [ ] averageEarningPerRide calculated (totalEarnings / completedRides)

## Frontend Screen Testing

### Passenger Rides Screen

- [ ] **Display**: Shows list of sample rides
- [ ] **Each Card Shows**:
  - Origin and destination
  - Driver name
  - Departure time
  - Distance
  - Available seats
  - Seat count badge

- [ ] **Interaction**: Tapping ride navigates to FarePreviewScreen

### Fare Preview Screen

- [ ] **Displays**:
  - Complete ride information
  - Pickup/dropoff fields
  - Fare breakdown (base, distance, peak hour info)
  - Total fare in highlighting

- [ ] **Input**: Pickup/dropoff fields allow editing
- [ ] **Button**: "Proceed to Booking" is enabled
- [ ] **Error**: Shows error message if API fails
- [ ] **Navigation**: Back button returns to rides list

### Booking Confirmation Screen

- [ ] **Displays**:
  - Ride details card
  - Journey details with location markers
  - Fare summary with total highlighted
  - Terms notification

- [ ] **Loading**: Shows indicator while creating booking
- [ ] **Success**: Navigates to PaymentScreen after booking created
- [ ] **Error**: Shows snackbar with error message
- [ ] **Buttons**: Confirm & Pay and Cancel options

### Payment Screen

- [ ] **Displays**:
  - Amount to pay (large, highlighted)
  - Booking ID
  - Ride details
  - Payment method options

- [ ] **Selection**: Can select MOCK payment method
- [ ] **Disabled**: Other payment methods show "Coming soon" and disabled
- [ ] **Security**: Shows lock icon with security message
- [ ] **Button**: Pay button disabled if not MOCK selected
- [ ] **Loading**: Shows spinner while processing
- [ ] **Error**: Shows snackbar if payment fails

### Payment Confirmation Screen

- [ ] **Success Path**:
  - Status icon (check circle) with green theme
  - "Payment Successful" title
  - Transaction ID displayed
  - Booking ID shown
  - Journey details displayed
  - Ride information shown

- [ ] **Failure Path**:
  - Status icon (error) with red theme
  - "Payment Failed" title
  - Error message
  - Try Again button available

- [ ] **Navigation**: Back navigation prevented
- [ ] **Actions**: Home button, (Share) / (Retry) based on status

## Integration Testing

### Full Booking Flow

1. [ ] **Create Ride**
   - Navigate to driver mode
   - Fill in all details
   - Create ride successfully
   - Note ride ID

2. [ ] **Preview Fare**
   - Switch to passenger mode
   - Select created ride
   - View fare breakdown
   - Confirm calculations

3. [ ] **Confirm Booking**
   - Click "Proceed to Booking"
   - Review details
   - Click "Confirm & Pay"

4. [ ] **Process Payment**
   - Select MOCK payment
   - Click Pay button
   - Payment processes
   - See confirmation

5. [ ] **Verify Earnings**
   - Query `GET /api/rides/:id`
   - Check `totalEarning` increased
   - Matches payment amount

### Multiple Bookings Same Ride

1. [ ] **Book Passenger 1**
   - Create booking with 10 km distance
   - Fare: ~150
   - Payment succeeds

2. [ ] **Book Passenger 2**
   - Create booking with 15 km distance
   - Fare: ~200 (slightly higher due to seat surcharge)
   - Payment succeeds

3. [ ] **Verify Total**
   - Ride totalEarning: ~350
   - Both bookings visible when querying

### Edge Cases

- [ ] **No Seats Available**
  - Ride with seats = 1, already 1 booked
  - Booking creation fails with proper error

- [ ] **Duplicate Booking**
  - Same passenger tries to book same ride twice
  - Second booking fails with error

- [ ] **Invalid Ride ID**
  - Fare preview with non-existent ride
  - Returns 404 error

- [ ] **Payment Retry**
  - Payment fails (20% chance with mock)
  - Ability to retry payment
  - Second try succeeds

## Database Verification

### Check Booking Records

```bash
npx prisma studio
# Navigate to Booking table
```

- [ ] Each booking has unique ID
- [ ] rideId, passengerId, distanceTraveledKm populated
- [ ] calculatedFare is set
- [ ] status is PENDING or COMPLETED
- [ ] createdAt and updatedAt set correctly

### Check Payment Records

```bash
npx prisma studio
# Navigate to Payment table
```

- [ ] Each payment has unique ID
- [ ] Linked to correct booking (bookingId)
- [ ] status is PENDING, COMPLETED, or FAILED
- [ ] amount matches booking fare
- [ ] transactionId generated for successful payments
- [ ] completedAt set for completed payments

### Check Ride Updates

```bash
npx prisma studio
# Navigate to Ride table
```

- [ ] estimatedMinEarning populated on creation
- [ ] estimatedMaxEarning populated on creation
- [ ] totalEarning starts at 0
- [ ] totalEarning increases after each successful payment
- [ ] totalEarning matches sum of completed booking fares

## Performance Testing

- [ ] **Load Time**: Screens load within 2 seconds
- [ ] **API Response**: Endpoints respond within 500ms
- [ ] **Database**: Queries execute efficiently
- [ ] **Memory**: No memory leaks on repeated bookings
- [ ] **Network**: Graceful handling of timeouts

## Regression Testing

- [ ] **Existing Functionality**:
  - Driver can still create rides
  - Ride update/cancel works
  - Booking requests (old system) still function
  - No breaking changes to existing APIs

- [ ] **Data Integrity**:
  - Old BookingRequest data not affected
  - Ride table additions don't break existing queries
  - Delete operations cascade correctly

## Browser/Device Testing

### Flutter App Testing

- [ ] **Android Emulator**: All screens display correctly
- [ ] **iOS Simulator** (if on Mac): All screens display correctly
- [ ] **Landscape Mode**: UI adapts properly
- [ ] **Different Screen Sizes**: Responsive layout works

### Backend Testing

- [ ] **Postman/curl**: All endpoints respond correctly
- [ ] **Different Content-Types**: JSON handling works
- [ ] **Invalid Input**: Proper error responses

## Accessibility Testing

- [ ] **Text**: Sufficient contrast, readable
- [ ] **Buttons**: Proper size for touch
- [ ] **Forms**: Clear labels and error messages
- [ ] **Navigation**: Intuitive flow

## Security Testing

- [ ] **Input Validation**: Invalid data rejected
- [ ] **SQL Injection**: Prisma prevents vulnerabilities
- [ ] **CORS**: Properly configured
- [ ] **Data**: No sensitive info in logs

## Final Checklist

- [ ] All APIs tested and working
- [ ] All screens tested and displaying correctly
- [ ] Full flow works end-to-end
- [ ] Database migrations applied
- [ ] No syntax errors
- [ ] Error handling implemented
- [ ] User experience is smooth
- [ ] Documentation complete

---

**Test Date**: ___________
**Tested By**: ___________
**Status**: [ ] PASS [ ] FAIL

If FAIL, noted issues:
_________________________________

