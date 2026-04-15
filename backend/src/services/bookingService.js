/**
 * Booking Service
 * Manages booking creation, fare calculation, and booking operations
 */

const prisma = require("../lib/prisma");
const fareCalculatorService = require("./fareCalculatorService");

/**
 * Create a booking with calculated fare
 * 
 * @param {Object} params {
 *   rideId: number,
 *   passengerId: number,
 *   pickupLat: number,
 *   pickupLng: number,
 *   dropoffLat: number,
 *   dropoffLng: number,
 *   distanceTraveledKm: number - Distance for this specific passenger
 * }
 * @returns {Object} - Booking with calculated fare
 */
async function createBooking({
    rideId,
    passengerId,
    pickupLat,
    pickupLng,
    dropoffLat,
    dropoffLng,
    distanceTraveledKm,
}) {
    try {
        // Validate ride exists
        const ride = await prisma.ride.findUnique({
            where: { id: rideId },
            include: { bookings: true },
        });

        if (!ride) {
            throw new Error(`Ride with ID ${rideId} not found`);
        }

        // Ensure passenger exists, create if not
        let passenger = await prisma.user.findUnique({
            where: { id: passengerId },
        });

        if (!passenger) {
            passenger = await prisma.user.create({
                data: {
                    id: passengerId,
                    name: `Passenger ${passengerId}`,
                    email: `passenger${passengerId}@cholo.app`,
                    role: 'passenger',
                },
            });
        }

        // Check if passenger already has a booking on this ride
        const existingBooking = await prisma.booking.findFirst({
            where: {
                AND: [
                    { rideId },
                    { passengerId },
                ],
            },
        });

        if (existingBooking) {
            throw new Error('This passenger already has a booking on this ride');
        }

        // Check seat availability
        if (ride.bookings.length >= ride.seats) {
            throw new Error('No seats available on this ride');
        }

        // Calculate fare
        const calculatedFare = fareCalculatorService.calculatePassengerFare({
            distanceKm: distanceTraveledKm,
            departureTime: ride.departureTime,
            seatsBooked: ride.bookings.length,
            totalSeats: ride.seats,
        });

        // Create booking
        const booking = await prisma.booking.create({
            data: {
                rideId,
                passengerId,
                pickupLat,
                pickupLng,
                dropoffLat,
                dropoffLng,
                distanceTraveledKm,
                calculatedFare,
                status: 'PENDING',
            },
            include: {
                ride: true,
            },
        });

        return {
            success: true,
            booking,
            message: 'Booking created successfully',
        };
    } catch (error) {
        throw new Error(`Booking creation failed: ${error.message}`);
    }
}

/**
 * Get booking details
 * 
 * @param {number} bookingId
 * @returns {Object}
 */
async function getBooking(bookingId) {
    try {
        const booking = await prisma.booking.findUnique({
            where: { id: bookingId },
            include: {
                ride: true,
                payment: true,
            },
        });

        if (!booking) {
            throw new Error(`Booking with ID ${bookingId} not found`);
        }

        return booking;
    } catch (error) {
        throw new Error(`Failed to get booking: ${error.message}`);
    }
}

/**
 * Get all bookings for a ride
 * 
 * @param {number} rideId
 * @returns {Array}
 */
async function getRideBookings(rideId) {
    try {
        const bookings = await prisma.booking.findMany({
            where: { rideId },
            include: {
                payment: true,
            },
        });

        return bookings;
    } catch (error) {
        throw new Error(`Failed to get ride bookings: ${error.message}`);
    }
}

/**
 * Get passenger bookings
 * 
 * @param {number} passengerId
 * @param {Object} filters - Optional filters { status, limit }
 * @returns {Array}
 */
async function getPassengerBookings(passengerId, filters = {}) {
    try {
        const bookings = await prisma.booking.findMany({
            where: {
                passengerId,
                ...(filters.status && { status: filters.status }),
            },
            include: {
                ride: true,
                payment: true,
            },
            take: filters.limit || undefined,
            orderBy: { createdAt: 'desc' },
        });

        return bookings;
    } catch (error) {
        throw new Error(`Failed to get passenger bookings: ${error.message}`);
    }
}

/**
 * Calculate and get fare preview before booking
 * Useful for showing passengers the estimated fare
 * 
 * @param {Object} params {
 *   rideId: number,
 *   distanceTraveledKm: number
 * }
 * @returns {Object}
 */
async function getFarePreview({ rideId, distanceTraveledKm }) {
    try {
        const ride = await prisma.ride.findUnique({
            where: { id: rideId },
            include: { bookings: true },
        });

        if (!ride) {
            throw new Error(`Ride with ID ${rideId} not found`);
        }

        const fare = fareCalculatorService.calculatePassengerFare({
            distanceKm: distanceTraveledKm,
            departureTime: ride.departureTime,
            seatsBooked: ride.bookings.length,
            totalSeats: ride.seats,
        });

        // Breakdown of fare
        const baseFarePart = fareCalculatorService.getFareConfig().baseFare;
        const perKmCharge = fareCalculatorService.getFareConfig().perKmCharge;
        const distanceCharge = distanceTraveledKm * perKmCharge;

        return {
            rideId,
            totalFare: fare,
            breakdown: {
                baseFare: baseFarePart,
                distanceCharge,
                distanceKm: distanceTraveledKm,
                isPeakHour: fareCalculatorService.isPeakHour(ride.departureTime),
                seatsAvailable: ride.seats - ride.bookings.length,
            },
        };
    } catch (error) {
        throw new Error(`Failed to calculate fare preview: ${error.message}`);
    }
}

/**
 * Cancel a booking (before payment)
 * 
 * @param {number} bookingId
 * @returns {Object}
 */
async function cancelBooking(bookingId) {
    try {
        const booking = await prisma.booking.findUnique({
            where: { id: bookingId },
            include: { payment: true },
        });

        if (!booking) {
            throw new Error(`Booking with ID ${bookingId} not found`);
        }

        // Can't cancel if payment is completed
        if (booking.payment?.status === 'COMPLETED') {
            throw new Error('Cannot cancel a paid booking. Request refund instead.');
        }

        // Cancel the booking
        const updatedBooking = await prisma.booking.update({
            where: { id: bookingId },
            data: { status: 'CANCELLED' },
        });

        return {
            success: true,
            booking: updatedBooking,
            message: 'Booking cancelled successfully',
        };
    } catch (error) {
        throw new Error(`Failed to cancel booking: ${error.message}`);
    }
}

/**
 * Get fare estimation when creating a ride
 * Shows driver the expected earning range
 * 
 * @param {Object} params {
 *   routeDistanceKm: number,
 *   departureTime: Date,
 *   totalSeats: number
 * }
 * @returns {Object}
 */
function getFareEstimation({
    routeDistanceKm,
    departureTime,
    totalSeats,
}) {
    return fareCalculatorService.calculateFareEstimation({
        routeDistanceKm,
        departureTime,
        totalSeats,
    });
}

module.exports = {
    createBooking,
    getBooking,
    getRideBookings,
    getPassengerBookings,
    getFarePreview,
    cancelBooking,
    getFareEstimation,
};
