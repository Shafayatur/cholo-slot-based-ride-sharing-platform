const prisma = require("../lib/prisma");
const bookingService = require("../services/bookingService");
const paymentService = require("../services/paymentService");

exports.createRide = async (req, res) => {
  try {
    const {
      driverId,
      origin,
      destination,
      originLat,
      originLng,
      destinationLat,
      destinationLng,
      routeDistanceKm,
      routeDurationMin,
      departureTime,
      seats,
    } = req.body;

    if (!driverId || !origin || !destination || !departureTime || !seats) {
      return res.status(400).json({ message: "All fields are required." });
    }

    const driverIdNum = Number(driverId);

    // Ensure driver exists, create if not
    let driver = await prisma.user.findUnique({
      where: { id: driverIdNum },
    });

    if (!driver) {
      driver = await prisma.user.create({
        data: {
          id: driverIdNum,
          name: `Driver ${driverIdNum}`,
          email: `driver${driverIdNum}@cholo.app`,
          role: 'driver',
        },
      });
    }

    // Calculate fare estimation for driver
    let fareEstimation = null;
    if (routeDistanceKm) {
      fareEstimation = bookingService.getFareEstimation({
        routeDistanceKm: Number(routeDistanceKm),
        departureTime: new Date(departureTime),
        totalSeats: Number(seats),
      });
    }

    const ride = await prisma.ride.create({
      data: {
        driverId: driverIdNum,
        origin,
        destination,
        departureTime: new Date(departureTime),
        seats: Number(seats),
        status: "PLANNED",
        originLat: originLat != null ? Number(originLat) : null,
        originLng: originLng != null ? Number(originLng) : null,
        destinationLat: destinationLat != null ? Number(destinationLat) : null,
        destinationLng: destinationLng != null ? Number(destinationLng) : null,
        routeDistanceKm: routeDistanceKm != null ? Number(routeDistanceKm) : null,
        routeDurationMin: routeDurationMin != null ? Number(routeDurationMin) : null,
        estimatedMinEarning: fareEstimation?.minEstimatedEarning || null,
        estimatedMaxEarning: fareEstimation?.maxEstimatedEarning || null,
        totalEarning: 0,
      },
    });

    res.status(201).json({
      message: "Ride created successfully",
      ride,
      fareEstimation,
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Get all available rides (for passengers to book)
exports.getAvailableRides = async (req, res) => {
  try {
    const now = new Date();

    const rides = await prisma.ride.findMany({
      where: {
        status: "PLANNED",
        departureTime: {
          gte: now, // Only future rides
        },
      },
      include: {
        bookings: true,
        driver: {
          select: {
            id: true,
            name: true,
            email: true,
          },
        },
      },
      orderBy: { departureTime: "asc" },
    });

    // Filter rides with available seats and add availability info
    const availableRides = rides
      .filter((ride) => ride.bookings.length < ride.seats)
      .map((ride) => ({
        ...ride,
        seatsBooked: ride.bookings.length,
        seatsAvailable: ride.seats - ride.bookings.length,
      }));

    res.json({
      success: true,
      count: availableRides.length,
      rides: availableRides,
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

exports.getRideById = async (req, res) => {
  try {
    const id = Number(req.params.id);

    const ride = await prisma.ride.findUnique({
      where: { id },
      include: {
        bookings: {
          include: {
            payment: true,
          },
        },
      },
    });

    if (!ride) {
      return res.status(404).json({ message: "Ride not found" });
    }

    // Calculate booking and earnings summary
    const completedBookings = ride.bookings.filter(
      (b) => b.payment?.status === "COMPLETED"
    );
    const totalEarnings = completedBookings.reduce(
      (sum, b) => sum + b.calculatedFare,
      0
    );

    res.json({
      ...ride,
      statistics: {
        totalBookings: ride.bookings.length,
        completedBookings: completedBookings.length,
        pendingBookings: ride.bookings.filter((b) => b.status === "PENDING").length,
        totalEarnings: Math.round(totalEarnings * 100) / 100,
        estimatedMinEarning: ride.estimatedMinEarning,
        estimatedMaxEarning: ride.estimatedMaxEarning,
        seatsBooked: ride.bookings.length,
        seatsAvailable: ride.seats - ride.bookings.length,
      },
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

exports.updateRideRoute = async (req, res) => {
  try {
    const id = Number(req.params.id);
    const {
      origin,
      destination,
      originLat,
      originLng,
      destinationLat,
      destinationLng,
      routeDistanceKm,
      routeDurationMin,
      departureTime,
      seats,
    } = req.body;

    const existingRide = await prisma.ride.findUnique({
      where: { id },
    });

    if (!existingRide) {
      return res.status(404).json({ message: "Ride not found" });
    }

    if (existingRide.status !== "PLANNED") {
      return res.status(400).json({
        message: "Route can only be changed before departure.",
      });
    }

    const updatedRide = await prisma.ride.update({
      where: { id },
      data: {
        origin: origin ?? existingRide.origin,
        destination: destination ?? existingRide.destination,
        departureTime: departureTime
          ? new Date(departureTime)
          : existingRide.departureTime,
        seats: seats ? Number(seats) : existingRide.seats,
        originLat: originLat != null ? Number(originLat) : existingRide.originLat,
        originLng: originLng != null ? Number(originLng) : existingRide.originLng,
        destinationLat: destinationLat != null ? Number(destinationLat) : existingRide.destinationLat,
        destinationLng: destinationLng != null ? Number(destinationLng) : existingRide.destinationLng,
        routeDistanceKm: routeDistanceKm != null ? Number(routeDistanceKm) : existingRide.routeDistanceKm,
        routeDurationMin: routeDurationMin != null ? Number(routeDurationMin) : existingRide.routeDurationMin,
      },
    });

    res.json({
      message: "Ride route updated successfully",
      ride: updatedRide,
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

exports.cancelRide = async (req, res) => {
  try {
    const id = Number(req.params.id);

    const existingRide = await prisma.ride.findUnique({
      where: { id },
    });

    if (!existingRide) {
      return res.status(404).json({ message: "Ride not found" });
    }

    if (existingRide.status !== "PLANNED") {
      return res.status(400).json({
        message: "Ride can only be cancelled before departure.",
      });
    }

    const cancelledRide = await prisma.ride.update({
      where: { id },
      data: {
        status: "CANCELLED",
      },
    });

    res.json({
      message: "Ride cancelled successfully",
      ride: cancelledRide,
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

exports.startRide = async (req, res) => {
  try {
    const id = Number(req.params.id);

    const existingRide = await prisma.ride.findUnique({
      where: { id },
    });

    if (!existingRide) {
      return res.status(404).json({ message: "Ride not found" });
    }

    if (existingRide.status !== "PLANNED") {
      return res.status(400).json({
        message: "Only a planned ride can be started.",
      });
    }

    const startedRide = await prisma.ride.update({
      where: { id },
      data: {
        status: "ONGOING",
      },
    });

    res.json({
      message: "Ride started successfully",
      ride: startedRide,
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Get all rides for a driver with earnings
exports.getDriverRides = async (req, res) => {
  try {
    const driverId = Number(req.params.driverId);
    const { status } = req.query;

    const rides = await prisma.ride.findMany({
      where: {
        driverId,
        ...(status && { status }),
      },
      include: {
        bookings: {
          include: {
            payment: true,
          },
        },
      },
      orderBy: { createdAt: "desc" },
    });

    const ridesWithEarnings = rides.map((ride) => {
      const completedBookings = ride.bookings.filter(
        (b) => b.payment?.status === "COMPLETED"
      );
      const totalEarnings = completedBookings.reduce(
        (sum, b) => sum + b.calculatedFare,
        0
      );

      return {
        ...ride,
        statistics: {
          totalBookings: ride.bookings.length,
          completedBookings: completedBookings.length,
          totalEarnings: Math.round(totalEarnings * 100) / 100,
          seatsBooked: ride.bookings.length,
          seatsAvailable: ride.seats - ride.bookings.length,
        },
      };
    });

    res.json(ridesWithEarnings);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Calculate fare estimation for a new ride
exports.calculateFareEstimation = async (req, res) => {
  try {
    const { routeDistanceKm, departureTime, totalSeats } = req.body;

    if (!routeDistanceKm || !departureTime || !totalSeats) {
      return res.status(400).json({
        message: "routeDistanceKm, departureTime, and totalSeats are required",
      });
    }

    const estimation = bookingService.getFareEstimation({
      routeDistanceKm: Number(routeDistanceKm),
      departureTime: new Date(departureTime),
      totalSeats: Number(totalSeats),
    });

    res.json({
      estimation,
      message: "Fare estimation calculated successfully",
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Get driver earnings summary
exports.getDriverEarnings = async (req, res) => {
  try {
    const driverId = Number(req.params.driverId);

    const earnings = await paymentService.getDriverEarningsSummary(driverId);

    res.json(earnings);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};