/**
 * Payment Controller
 * Handles booking creation, fare calculation, and payment processing endpoints
 */

const bookingService = require("../services/bookingService");
const paymentService = require("../services/paymentService");

/**
 * Create a booking and calculate fare
 * POST /api/bookings/create
 */
exports.createBooking = async (req, res) => {
    try {
        const {
            rideId,
            passengerId,
            pickupLat,
            pickupLng,
            dropoffLat,
            dropoffLng,
            distanceTraveledKm,
        } = req.body;

        if (!rideId || !passengerId || !distanceTraveledKm) {
            return res.status(400).json({
                message: "rideId, passengerId, and distanceTraveledKm are required",
            });
        }

        const result = await bookingService.createBooking({
            rideId: Number(rideId),
            passengerId: Number(passengerId),
            pickupLat: pickupLat ? Number(pickupLat) : null,
            pickupLng: pickupLng ? Number(pickupLng) : null,
            dropoffLat: dropoffLat ? Number(dropoffLat) : null,
            dropoffLng: dropoffLng ? Number(dropoffLng) : null,
            distanceTraveledKm: Number(distanceTraveledKm),
        });

        res.status(201).json(result);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Get fare preview for a ride
 * POST /api/bookings/fare-preview
 */
exports.getFarePreview = async (req, res) => {
    try {
        const { rideId, distanceTraveledKm } = req.body;

        if (!rideId || !distanceTraveledKm) {
            return res.status(400).json({
                message: "rideId and distanceTraveledKm are required",
            });
        }

        const preview = await bookingService.getFarePreview({
            rideId: Number(rideId),
            distanceTraveledKm: Number(distanceTraveledKm),
        });

        res.json(preview);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Get booking details
 * GET /api/bookings/:id
 */
exports.getBooking = async (req, res) => {
    try {
        const bookingId = Number(req.params.id);

        const booking = await bookingService.getBooking(bookingId);

        res.json(booking);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Get all bookings for a ride
 * GET /api/bookings/ride/:rideId
 */
exports.getRideBookings = async (req, res) => {
    try {
        const rideId = Number(req.params.rideId);

        const bookings = await bookingService.getRideBookings(rideId);

        res.json(bookings);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Get all bookings for a passenger
 * GET /api/bookings/passenger/:passengerId
 */
exports.getPassengerBookings = async (req, res) => {
    try {
        const passengerId = Number(req.params.passengerId);
        const { status, limit } = req.query;

        const bookings = await bookingService.getPassengerBookings(passengerId, {
            status,
            limit: limit ? Number(limit) : undefined,
        });

        res.json(bookings);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Cancel a booking
 * PUT /api/bookings/:id/cancel
 */
exports.cancelBooking = async (req, res) => {
    try {
        const bookingId = Number(req.params.id);

        const result = await bookingService.cancelBooking(bookingId);

        res.json(result);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Process payment for a booking
 * POST /api/payments/process
 */
exports.processPayment = async (req, res) => {
    try {
        const { bookingId, rideId, amount, paymentMethod } = req.body;

        if (!bookingId || !rideId || !amount) {
            return res.status(400).json({
                message: "bookingId, rideId, and amount are required",
            });
        }

        const result = await paymentService.processPayment({
            bookingId: Number(bookingId),
            rideId: Number(rideId),
            amount: Number(amount),
            paymentMethod: paymentMethod || "MOCK",
        });

        res.status(result.success ? 201 : 400).json(result);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Process refund for a booking
 * POST /api/payments/:bookingId/refund
 */
exports.processRefund = async (req, res) => {
    try {
        const bookingId = Number(req.params.bookingId);

        const result = await paymentService.processRefund(bookingId);

        res.json(result);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Get payment summary for a ride
 * GET /api/payments/ride/:rideId/summary
 */
exports.getRidePaymentSummary = async (req, res) => {
    try {
        const rideId = Number(req.params.rideId);

        const summary = await paymentService.getRidePaymentSummary(rideId);

        res.json(summary);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

/**
 * Get driver earnings summary
 * GET /api/payments/driver/:driverId/earnings
 */
exports.getDriverEarnings = async (req, res) => {
    try {
        const driverId = Number(req.params.driverId);
        const { status } = req.query;

        const earnings = await paymentService.getDriverEarningsSummary(driverId, {
            status,
        });

        res.json(earnings);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};
