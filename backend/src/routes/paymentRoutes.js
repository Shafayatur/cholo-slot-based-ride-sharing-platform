const express = require("express");
const router = express.Router();
const paymentController = require("../controllers/paymentController");

// Booking endpoints
router.post("/bookings/create", paymentController.createBooking);
router.post("/bookings/fare-preview", paymentController.getFarePreview);
router.get("/bookings/:id", paymentController.getBooking);
router.get("/bookings/ride/:rideId", paymentController.getRideBookings);
router.get("/bookings/passenger/:passengerId", paymentController.getPassengerBookings);
router.put("/bookings/:id/cancel", paymentController.cancelBooking);

// Payment endpoints
router.post("/payments/process", paymentController.processPayment);
router.post("/payments/:bookingId/refund", paymentController.processRefund);
router.get("/payments/ride/:rideId/summary", paymentController.getRidePaymentSummary);
router.get("/payments/driver/:driverId/earnings", paymentController.getDriverEarnings);

module.exports = router;
