/**
 * Fare Calculator Service
 * Responsible for calculating fares based on distance, ride conditions, and other factors
 * Designed to be easily extended with additional pricing rules
 */

// Configurable fare parameters
const FARE_CONFIG = {
    // Base fare in currency units
    baseFare: 50,

    // Per-kilometer charge
    perKmCharge: 10,

    // Peak hour multiplier (1.0 = no multiplier, 1.5 = 50% increase)
    peakHourMultiplier: 1.2,

    // Off-peak hour multiplier
    offPeakMultiplier: 1.0,

    // Seat availability surcharge (per empty seat)
    seatSurcharge: 5,

    // Minimum fare to ensure profitability
    minimumFare: 75,
};

/**
 * Calculate if current time is peak hours
 * @param {Date} departureTime - The ride departure time
 * @returns {boolean}
 */
function isPeakHour(departureTime) {
    const hour = new Date(departureTime).getHours();
    // Peak hours: 7-9 AM and 5-8 PM
    return (hour >= 7 && hour <= 9) || (hour >= 17 && hour <= 20);
}

/**
 * Get time-based multiplier
 * @param {Date} departureTime
 * @returns {number}
 */
function getTimeMultiplier(departureTime) {
    return isPeakHour(departureTime)
        ? FARE_CONFIG.peakHourMultiplier
        : FARE_CONFIG.offPeakMultiplier;
}

/**
 * Calculate seat surcharge based on available seats
 * @param {number} seatsBooked - Number of seats already booked
 * @param {number} totalSeats - Total seats in ride
 * @returns {number}
 */
function calculateSeatSurcharge(seatsBooked, totalSeats) {
    const emptySeatCount = totalSeats - seatsBooked;
    return Math.max(0, emptySeatCount * FARE_CONFIG.seatSurcharge);
}

/**
 * Calculate fare for a single passenger
 * 
 * @param {Object} params {
 *   distanceKm: number - Distance traveled by passenger,
 *   departureTime: Date - Ride departure time,
 *   seatsBooked: number - Number of seats already booked,
 *   totalSeats: number - Total seats in ride,
 *   condition: string - Ride condition (e.g., 'normal', 'rainy')
 * }
 * @returns {number} - Calculated fare
 */
function calculatePassengerFare({
    distanceKm,
    departureTime,
    seatsBooked = 0,
    totalSeats = 4,
    condition = 'normal',
}) {
    // Validate input
    if (!distanceKm || distanceKm < 0) {
        throw new Error('Distance must be a positive number');
    }

    // Base calculation
    let fare = FARE_CONFIG.baseFare + (distanceKm * FARE_CONFIG.perKmCharge);

    // Apply time multiplier (peak/off-peak)
    const timeMultiplier = getTimeMultiplier(departureTime);
    fare = fare * timeMultiplier;

    // Add seat surcharge (if seats are filling up)
    const seatSurcharge = calculateSeatSurcharge(seatsBooked, totalSeats);
    fare += seatSurcharge;

    // Apply weather/condition multiplier
    if (condition === 'rainy' || condition === 'snow') {
        fare = fare * 1.1; // 10% increase for bad weather
    }

    // Ensure minimum fare
    fare = Math.max(fare, FARE_CONFIG.minimumFare);

    // Round to nearest currency unit
    return Math.round(fare * 100) / 100;
}

/**
 * Calculate fare estimation range for ride creation
 * Shows driver the expected minimum and maximum earnings
 * 
 * Minimum: 1 passenger × 1 km (worst case scenario)
 * Maximum: all seats booked × full route distance (best case scenario)
 * 
 * @param {Object} params {
 *   routeDistanceKm: number,
 *   departureTime: Date,
 *   totalSeats: number
 * }
 * @returns {Object} { minEstimatedEarning, maxEstimatedEarning }
 */
function calculateFareEstimation({
    routeDistanceKm,
    departureTime,
    totalSeats = 4,
}) {
    if (!routeDistanceKm || routeDistanceKm < 0) {
        throw new Error('Route distance must be a positive number');
    }

    // Minimum: 1 passenger traveling only 1 km with maximum seat surcharge
    const minFarePerPassenger = calculatePassengerFare({
        distanceKm: 1, // Minimum 1 km
        departureTime,
        seatsBooked: 0, // No seats booked yet = maximum surcharge
        totalSeats,
    });
    const minEstimatedEarning = minFarePerPassenger; // Only 1 passenger

    // Maximum: All seats booked with full route distance
    // Each passenger pays for the full route distance with progressively lower surcharge as more passengers join
    let totalMaxEarning = 0;
    for (let i = 0; i < totalSeats; i++) {
        const fare = calculatePassengerFare({
            distanceKm: routeDistanceKm, // Full route distance
            departureTime,
            seatsBooked: i, // i-th passenger sees i seats already booked
            totalSeats,
        });
        totalMaxEarning += fare;
    }

    return {
        minEstimatedEarning: Math.round(minEstimatedEarning * 100) / 100,
        maxEstimatedEarning: Math.round(totalMaxEarning * 100) / 100,
    };
}

/**
 * Calculate total driver earnings from multiple bookings
 * 
 * @param {Array} bookings - Array of booking objects with calculatedFare
 * @returns {number}
 */
function calculateTotalEarnings(bookings) {
    return bookings.reduce((total, booking) => total + booking.calculatedFare, 0);
}

/**
 * Update fare configuration (for admin/dynamic pricing)
 * 
 * @param {Object} newConfig - Partial config object
 */
function updateFareConfig(newConfig) {
    Object.assign(FARE_CONFIG, newConfig);
}

/**
 * Get current fare configuration
 * 
 * @returns {Object}
 */
function getFareConfig() {
    return { ...FARE_CONFIG };
}

module.exports = {
    calculatePassengerFare,
    calculateFareEstimation,
    calculateTotalEarnings,
    updateFareConfig,
    getFareConfig,
    isPeakHour,
    getTimeMultiplier,
};
