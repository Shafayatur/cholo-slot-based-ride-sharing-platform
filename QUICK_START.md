# Quick Start Guide - Payment System

## Quick Setup (2 minutes)

### 1. Database Migration

```bash
cd backend
npx prisma migrate deploy
```

### 2. Start Backend

```bash
cd backend
npm run dev
```

Server will run on `http://localhost:5000`

### 3. Start Frontend

In a new terminal:

```bash
cd frontend
flutter run
```

## Quick Test Flow (5 minutes)

### Step 1: Create a Ride (Driver Mode)

1. Open app and stay on "Driver Mode" tab
2. Fill in ride details:
   - **From**: Kathmandu Bus Station
   - **To**: Bhaktapur Durbar Square
   - **Distance**: 15.5 km
   - **Time**: Pick any future time
   - **Seats**: 4

3. Click "Create Ride"
4. **Note down the Ride ID and estimates**

### Step 2: Book a Ride (Passenger Mode)

1. Switch to "Book Ride" tab
2. Select the ride you just created
3. Review the fare estimate
4. Click "Proceed to Booking"

### Step 3: Confirm Booking

1. Review all details
2. Click "Confirm & Pay"
3. Wait for booking to be created

### Step 4: Make Payment

1. Select "Mock Payment (Test)"
2. Click "Pay Rs [AMOUNT]"
3. *Note: 80% success rate for testing*

### Step 5: View Confirmation

1. Check booking status
2. View transaction details
3. Click "Back to Home"

## Verify Earnings Updated

### Via API

```bash
curl http://localhost:5000/api/rides/1
```

Look for updated fields:
- `estimatedMinEarning`
- `estimatedMaxEarning`
- `totalEarning` (should increase after payment)

### Via Prisma Studio

```bash
cd backend
npx prisma studio
```

Navigate to:
- **Ride table** → View totalEarning field
- **Booking table** → View created bookings
- **Payment table** → View transaction records

## API Quick Reference

### Get Ride with Earnings

```bash
curl http://localhost:5000/api/rides/1
```

### Calculate Fare

```bash
curl -X POST http://localhost:5000/api/payments/bookings/fare-preview \
  -H "Content-Type: application/json" \
  -d '{
    "rideId": 1,
    "distanceTraveledKm": 15.5
  }'
```

### Get Driver Earnings

```bash
curl http://localhost:5000/api/payments/driver/1/earnings
```

### Payment Summary

```bash
curl http://localhost:5000/api/payments/ride/1/summary
```

## Sample Data

### Test Rides (Hardcoded in Frontend)

```javascript
[
  {
    id: 1,
    origin: "Kathmandu Bus Station",
    destination: "Bhaktapur Durbar Square",
    driver: "Ram Kumar",
    departureTime: "10:00 AM",
    seats: 4,
    seatsBooked: 1,
    routeDistanceKm: 15.5,
  },
  {
    id: 2,
    origin: "Thamel, Kathmandu",
    destination: "Pokhara",
    driver: "Sita Sharma",
    departureTime: "2:00 PM",
    seats: 5,
    seatsBooked: 2,
    routeDistanceKm: 200,
  },
  // ... more rides
]
```

## Key Endpoints Reference

| Method | Endpoint | Purpose |
|--------|----------|---------|
| POST | `/api/rides` | Create ride |
| GET | `/api/rides/:id` | Get ride details |
| GET | `/api/rides/driver/:driverId` | Get driver's rides |
| POST | `/api/rides/estimate-fare` | Estimate fare |
| POST | `/api/payments/bookings/fare-preview` | Get fare preview |
| POST | `/api/payments/bookings/create` | Create booking |
| POST | `/api/payments/payments/process` | Process payment |
| GET | `/api/payments/ride/:rideId/summary` | Get payment summary |
| GET | `/api/payments/driver/:driverId/earnings` | Get driver earnings |

## Common Test Cases

### Test Case 1: Full Booking & Payment

```
1. Create ride (Driver)
2. Select ride (Passenger)
3. Confirm booking
4. Process payment
5. Verify earning updated
Status: ✅ Ready to test
```

### Test Case 2: Fare Variation with Distance

```
Same ride, different distances:
- 10 km: Rs 150
- 20 km: Rs 250
- 50 km: Rs 550
Status: ✅ Ready to test
```

### Test Case 3: Multiple Bookings Same Ride

```
1. Create ride with 4 seats
2. Book passenger 1 (distance: 10 km) → Fare: ~150
3. Book passenger 2 (distance: 8 km) → Fare: ~130
   (Seat surcharge affects fare)
4. Check total earnings: ~280
Status: ✅ Ready to test
```

### Test Case 4: Payment Failure & Retry

```
1. Process payment
2. If fails (20% chance), retry
3. Verify successful payment on retry
Status: ✅ Ready to test
```

## Debugging Tips

### Check Backend Logs

```bash
# Terminal where you ran: npm run dev
# Look for:
# - POST /api/payments/bookings/create
# - POST /api/payments/payments/process
# - GET /api/rides/1
```

### Check Flutter Logs

```bash
# Terminal where you ran: flutter run
# Search for:
# - "PaymentApiService"
# - "Error"
# - "Exception"
```

### Database Check

```bash
# Verify mutations in Prisma Studio
npx prisma studio
# Then check:
# - Booking table (should have new records)
# - Payment table (should show processed payments)
# - Ride table (totalEarning should increase)
```

### Mock Payment Success Rate

Edit `backend/src/services/paymentService.js`:

```javascript
// Current: 80% success
const mockPaymentSuccess = Math.random() < 0.8;

// For testing: 100% success
const mockPaymentSuccess = true;

// For testing: Always fail
const mockPaymentSuccess = false;
```

## Troubleshooting

### "Cannot GET /api/rides/1"

**Check**:
1. Backend is running on port 5000
2. Ride was created successfully
3. Use correct ride ID

### Payment Status: FAILED

**Expected**: 20% of payments fail by design (for testing)  
**Solution**: Click "Try Again" to retry

### "No seats available"

**Check**: 
- Ride has available seats
- Not booking same passenger twice

### Flutter can't connect to backend

**Check**:
- Backend running: `lsof -i :5000`
- URL is correct: `http://10.0.2.2:5000` (for android emulator)

## What's Implemented ✅

- [x] Dynamic fare calculation
- [x] Fare estimation for drivers
- [x] Booking creation with calculated fare
- [x] Mock payment processing
- [x] Driver earnings tracking
- [x] Full UI screens with validation
- [x] Temporary passenger simulation
- [x] Payment confirmation flow

## What's Not Implemented (Can Add Later) 

- [ ] Real payment gateway (Stripe, Razorpay)
- [ ] Real passenger module
- [ ] User authentication
- [ ] Advanced cancellation policies
- [ ] Refund processing
- [ ] SMS/Email notifications

---

**Need Help?** Check `PAYMENT_SYSTEM.md` for detailed documentation.
