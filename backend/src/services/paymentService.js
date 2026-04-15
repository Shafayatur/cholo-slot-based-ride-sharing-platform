/**
 * Payment Service
 * Handles payment processing (mock for now, easily extensible for real gateways)
 * Manages payment status, transactions, and driver earnings updates
 */

const prisma = require("../lib/prisma");
const fareCalculatorService = require("./fareCalculatorService");

/**
 * Process a mock payment for a booking
 * 
 * @param {Object} params {
 *   bookingId: number,
 *   rideId: number,
 *   amount: number,
 *   paymentMethod: string - 'MOCK', 'CARD', 'UPI', etc.
 * }
 * @returns {Object} - Payment object with status
 */
async function processPayment({
    bookingId,
    rideId,
    amount,
    paymentMethod = 'MOCK',
}) {
    try {
        // Validate booking exists
        const booking = await prisma.booking.findUnique({
            where: { id: bookingId },
            include: { ride: true },
        });

        if (!booking) {
            throw new Error(`Booking with ID ${bookingId} not found`);
        }

        // Check if payment already exists
        const existingPayment = await prisma.payment.findUnique({
            where: { bookingId },
        });

        if (existingPayment) {
            throw new Error(`Payment already exists for booking ${bookingId}`);
        }

        // For mock payment, randomly succeed or fail (80% success rate)
        const mockPaymentSuccess = Math.random() < 0.8;

        // Create payment record
        const payment = await prisma.payment.create({
            data: {
                bookingId,
                amount,
                paymentMethod,
                status: mockPaymentSuccess ? 'COMPLETED' : 'FAILED',
                transactionId: mockPaymentSuccess ? generateTransactionId() : null,
                completedAt: mockPaymentSuccess ? new Date() : null,
            },
        });

        // If payment succeeded, update booking and ride earnings
        if (mockPaymentSuccess) {
            // Update booking status
            await prisma.booking.update({
                where: { id: bookingId },
                data: { status: 'COMPLETED' },
            });

            // Update ride total earnings
            await prisma.ride.update({
                where: { id: rideId },
                data: {
                    totalEarning: {
                        increment: amount,
                    },
                },
            });
        }

        return {
            success: mockPaymentSuccess,
            payment,
            message: mockPaymentSuccess
                ? 'Payment processed successfully'
                : 'Payment failed. Please try again.',
        };
    } catch (error) {
        throw new Error(`Payment processing failed: ${error.message}`);
    }
}

/**
 * Handle refund for a booking
 * 
 * @param {number} bookingId
 * @returns {Object}
 */
async function processRefund(bookingId) {
    try {
        const payment = await prisma.payment.findUnique({
            where: { bookingId },
            include: { booking: { include: { ride: true } } },
        });

        if (!payment) {
            throw new Error(`Payment not found for booking ${bookingId}`);
        }

        if (payment.status !== 'COMPLETED') {
            throw new Error('Can only refund completed payments');
        }

        // Update payment status
        const updatedPayment = await prisma.payment.update({
            where: { bookingId },
            data: {
                status: 'REFUNDED',
                updatedAt: new Date(),
            },
        });

        // Update booking status
        await prisma.booking.update({
            where: { id: bookingId },
            data: { status: 'CANCELLED' },
        });

        // Reduce ride earnings
        await prisma.ride.update({
            where: { id: payment.booking.rideId },
            data: {
                totalEarning: {
                    decrement: payment.amount,
                },
            },
        });

        return {
            success: true,
            payment: updatedPayment,
            message: 'Refund processed successfully',
        };
    } catch (error) {
        throw new Error(`Refund processing failed: ${error.message}`);
    }
}

/**
 * Get payment details for a ride
 * 
 * @param {number} rideId
 * @returns {Object}
 */
async function getRidePaymentSummary(rideId) {
    try {
        // Get ride with all bookings and payments
        const ride = await prisma.ride.findUnique({
            where: { id: rideId },
            include: {
                bookings: {
                    include: {
                        payment: true,
                    },
                },
            },
        });

        if (!ride) {
            throw new Error(`Ride with ID ${rideId} not found`);
        }

        // Calculate summary
        const completedPayments = ride.bookings
            .filter(b => b.payment?.status === 'COMPLETED')
            .map(b => ({
                bookingId: b.id,
                passengerId: b.passengerId,
                fare: b.calculatedFare,
                transactionId: b.payment.transactionId,
                completedAt: b.payment.completedAt,
            }));

        const pendingPayments = ride.bookings
            .filter(b => b.payment?.status === 'PENDING')
            .length;

        const failedPayments = ride.bookings
            .filter(b => b.payment?.status === 'FAILED')
            .length;

        const totalCollected = completedPayments.reduce((sum, p) => sum + p.fare, 0);

        return {
            rideId,
            totalEarning: ride.totalEarning,
            estimatedMinEarning: ride.estimatedMinEarning,
            estimatedMaxEarning: ride.estimatedMaxEarning,
            completedPayments,
            completedCount: completedPayments.length,
            pendingCount: pendingPayments,
            failedCount: failedPayments,
            totalBookings: ride.bookings.length,
        };
    } catch (error) {
        throw new Error(`Failed to get payment summary: ${error.message}`);
    }
}

/**
 * Get driver earnings summary
 * 
 * @param {number} driverId
 * @param {Object} filters - Optional: { status, dateRange }
 * @returns {Object}
 */
async function getDriverEarningsSummary(driverId, filters = {}) {
    try {
        const rides = await prisma.ride.findMany({
            where: {
                driverId,
                ...(filters.status && { status: filters.status }),
            },
            include: {
                bookings: {
                    include: {
                        payment: true,
                    },
                },
            },
        });

        const totalEarnings = rides.reduce((sum, ride) => sum + ride.totalEarning, 0);
        const completedRides = rides.filter(r => r.status === 'COMPLETED').length;
        const totalPassengers = rides.reduce((sum, ride) => {
            return sum + ride.bookings.filter(b => b.payment?.status === 'COMPLETED').length;
        }, 0);

        return {
            driverId,
            totalEarnings: Math.round(totalEarnings * 100) / 100,
            completedRides,
            totalPassengers,
            averageEarningPerRide: completedRides > 0
                ? Math.round((totalEarnings / completedRides) * 100) / 100
                : 0,
            rides: rides.map(ride => ({
                rideId: ride.id,
                totalEarning: ride.totalEarning,
                status: ride.status,
                bookingCount: ride.bookings.length,
                completedBookings: ride.bookings.filter(b => b.payment?.status === 'COMPLETED').length,
            })),
        };
    } catch (error) {
        throw new Error(`Failed to get driver earnings: ${error.message}`);
    }
}

/**
 * Generate a unique transaction ID for real payment gateways
 * 
 * @returns {string}
 */
function generateTransactionId() {
    return `TXN_${Date.now()}_${Math.random().toString(36).substr(2, 9).toUpperCase()}`;
}

module.exports = {
    processPayment,
    processRefund,
    getRidePaymentSummary,
    getDriverEarningsSummary,
    generateTransactionId,
};
