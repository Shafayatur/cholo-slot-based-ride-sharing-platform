# Driver Earnings System - Complete Guide

## Overview

The driver earnings system calculates estimated and actual earnings based on:
- **Route distance** and **passenger count**
- **Time of travel** (peak vs off-peak hours)
- **Seat availability** surcharges
- **Payment completion** from passengers

---

## How It Works

### 1. Driver Creates a Ride

When a driver creates a ride in **Driver Mode** tab:

```
Input:
- Origin: Kathmandu Bus Station
- Destination: Bhaktapur Durbar Square
- Distance: 15.5 km
- Departure: 8:00 AM (PEAK HOUR)
- Seats: 4
```

**Estimated Earnings Dialog Shows:**

| Scenario | Calculation | Result |
|----------|-------------|--------|
| **Minimum** | 1 passenger, full distance<br/>Base(50) + Distance(15.5×10) + Peak×1.2 + Min(75) | Rs ~230 |
| **Maximum** | 4 passengers × full distance<br/>Each pays ~155 + seat surcharge | Rs ~680 |

Formula for **one passenger fare**:
```
baseFare(50) + (distanceKm × 10) × peakMultiplier(1.2) + seatSurcharge
= 50 + (15.5 × 10) × 1.2 + seatSurcharge
= 50 + 186 + surcharge
= ~240+ per passenger
```

### 2. Real-Time Earnings Updates

**When Passenger 1 Books & Pays:**
- Passenger 1 pays Rs 240
- Driver's total increases: **Rs 240**
- Ride shows: "1/4 seats booked"

**When Passenger 2 Books & Pays:**
- Passenger 2 also pays Rs 240 (same distance)
- Driver's total increases: **Rs 480**
- Ride shows: "2/4 seats booked"

**When Passenger 3 & 4 Book & Pay:**
- Same process
- **Final Total: Rs 960** (4 passengers × ~240 each)

> **Note:** Actual fare varies based on:
> - Each passenger's traveled distance (might be less than full route)
> - Seat availability when they book
> - Payment success (80% success rate for mock payments)

---

## Key Components

### Backend Calculation (Server-side)

**File:** `backend/src/services/fareCalculatorService.js`

```javascript
FARE_CONFIG = {
  baseFare: 50,              // Fixed starting charge
  perKmCharge: 10,           // Rs per km
  peakHourMultiplier: 1.2,   // 7-9 AM, 5-8 PM = +20%
  seatSurcharge: 5,          // Per empty seat
  minimumFare: 75            // Guaranteed minimum
}
```

**Time-based Multipliers:**
- **Peak Hours** (7-9 AM, 5-8 PM): 1.2x multiplier (+20%)
- **Off-Peak**: 1.0x multiplier (no change)

**Seat Surcharge Logic:**
- Empty seats charge Rs 5 each
- Incentivizes full bookings
- Automatically decreases as more passengers book

### Frontend Display

**3 Screens Show Earnings:**

#### 1. **Ride Creation Dialog**
Shows immediate estimated range after ride is created.

#### 2. **Driver Mode Tab**
- Shows all created rides with status
- Live updates as bookings arrive
- "Pending Bookings" counter

#### 3. **My Earnings Tab** (NEW)
Complete dashboard with:
- Total earnings across all rides
- Per-ride estimated vs actual earnings
- Booking breakdown for each ride
- Real-time passenger count

---

## Example Walkthrough

### Scenario: Driver Creates Route at 8 AM

**Ride Details:**
- Origin: Thamel
- Destination: Pokhara
- Distance: 200 km
- Departure: 8:00 AM (PEAK HOUR)
- Seats: 5

**At Creation:**
```
Dialog shows:
✓ Minimum Earning: Rs 2,400
  (1 passenger @ 200km × 1.2 peak multiplier)
✓ Maximum Earning: Rs 10,800
  (5 passengers × ~2,160 each with surcharge)
```

**As Bookings Arrive:**

| Time | Event | Passenger Fare | Running Total | Display |
|------|-------|---|---|---|
| 8:15 | Passenger 1 books & pays | Rs 2,400 | Rs 2,400 | 1/5 seats, Rs 2,400 |
| 8:30 | Passenger 2 books & pays | Rs 2,395 | Rs 4,795 | 2/5 seats, Rs 4,795 |
| 9:00 | Passenger 3 books & pays | Rs 2,390 | Rs 7,185 | 3/5 seats, Rs 7,185 |
| 9:30 | Passenger 4 payment fails | — | Rs 7,185 | 3/5 seats + 1 pending |
| 9:45 | Passenger 4 retries & pays | Rs 2,390 | Rs 9,575 | 4/5 seats, Rs 9,575 |

**Final Status:**
- Estimated Range: Rs 2,400 - Rs 10,800
- Actual Earned: Rs 9,575
- Utilization: 4/5 seats (80%)
- Difference: Passenger 5 no-show

---

## API Endpoints

### Get Driver Earnings

```bash
GET /api/rides/driver/:driverId
```

Response includes:
```json
{
  "rides": [
    {
      "id": 1,
      "origin": "Thamel",
      "destination": "Pokhara",
      "estimatedMinEarning": 2400,    // Minimum per distance
      "estimatedMaxEarning": 10800,   // Maximum fully booked
      "totalEarning": 9575,            // Actual from payments
      "statistics": {
        "totalBookings": 4,
        "completedBookings": 4,
        "pendingBookings": 1,
        "totalEarnings": 9575,
        "seatsBooked": 4,
        "seatsAvailable": 1
      }
    }
  ]
}
```

### Get Ride Details with Earnings

```bash
GET /api/rides/:rideId
```

Returns ride + booking breakdown with per-passenger fares.

---

## How Driver Sees Earnings

### Method 1: Immediate Feedback (Dialog)
✅ After creating a ride → Shows estimated range

### Method 2: Driver Mode Tab
✅ Live booking counter → Shows "1/4 seats"
✅ Can see pending bookings

### Method 3: My Earnings Tab (NEW)
✅ Dedicated dashboard
✅ Total earnings summary
✅ Per-ride breakdown
✅ Estimated vs Actual comparison
✅ Real-time updates (refresh button)

---

## Calculation Examples

### Example 1: Short Urban Route

**Condition:**
- Distance: 5 km
- Time: 6:00 PM (Peak)
- Seats: 4
- Passengers: 2 completed

**Per-Passenger Fare:**
```
baseFare(50) + (5 × 10) × 1.2(peak) + seatSurcharge(5)
= 50 + 50 × 1.2 + 5
= 50 + 60 + 5
= Rs 115 (single passenger shown)
```

**Driver Earnings:**
- Estimated: Rs 115 (min) to Rs 460 (max ÷ 4)
- Actual: Rs 230 (2 × ~115)

### Example 2: Long Route Off-Peak

**Condition:**
- Distance: 100 km
- Time: 11:00 AM (Off-Peak)
- Seats: 6
- Passengers: 3 completed

**Per-Passenger Fare:**
```
baseFare(50) + (100 × 10) × 1.0(off-peak) + minimal surcharge
= 50 + 1000 + 0
= Rs 1,050 (minimum fare is 75, so max applies)
```

**Driver Earnings:**
- Estimated: Rs 1,050 (min) to Rs 6,300 (fully booked)
- Actual: Rs 3,150 (3 × ~1,050)

---

## Key Features Implemented ✅

- [x] Estimated min/max earnings shown at ride creation
- [x] Real-time total earnings update as payments complete
- [x] Passenger count display (seats booked / total seats)
- [x] Peak hour multiplier (1.2x during 7-9 AM, 5-8 PM)
- [x] Seat surcharge system (Rs 5 per empty seat)
- [x] Payment status tracking (completed vs pending)
- [x] Earnings dashboard with per-ride breakdown
- [x] Error handling for payment failures
- [x] Refresh button to sync latest data

---

## Configuration (Easily Customizable)

To adjust pricing:

**File:** `backend/src/services/fareCalculatorService.js`

```javascript
const FARE_CONFIG = {
  baseFare: 50,              // Change base amount
  perKmCharge: 10,           // Change per-km rate
  peakHourMultiplier: 1.2,   // Change peak markup (1.5 = 50%)
  seatSurcharge: 5,          // Change surcharge per empty seat
  minimumFare: 75            // Change minimum guarantee
}
```

Then API automatically recalculates for all future rides.

---

## Testing the System

### Step 1: Create Ride in Driver Mode
→ See estimated earnings dialog

### Step 2: Switch to Book Ride Tab
→ Select the ride you created

### Step 3: Complete Booking & Payment  
→ See confirmation with amount paid

### Step 4: Check My Earnings Tab
→ See updated total earnings
→ Refresh to sync latest bookings

### Step 5: Create More Rides
→ View multiple rides in dashboard
→ Total earnings accumulates

---

## Next Steps (Future Enhancements)

- [ ] Real payment gateway integration (Stripe/Razorpay)
- [ ] Weekly earnings summary & graphs
- [ ] Instant notifications for bookings
- [ ] Rating system by passengers
- [ ] Bonus multipliers for ratings
- [ ] Tax calculation
- [ ] Withdrawal tracking
- [ ] Historical earnings charts

---

## Summary

**Driver Earning Flow:**
1. Driver creates ride → See estimated Rs 2,400 - Rs 10,800
2. Passenger 1 books & pays Rs 2,400 → Driver total: Rs 2,400
3. Passenger 2 books & pays Rs 2,400 → Driver total: Rs 4,800
4. Passenger 3 books & pays Rs 2,400 → Driver total: Rs 7,200
5. Passenger 4 books & pays Rs 2,400 → Driver total: Rs 9,600

**Passenger Payments = Driver Total Earnings**

✅ Everything is live, real-time, and fully functional!
