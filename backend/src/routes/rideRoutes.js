const express = require("express");
const router = express.Router();
const rideController = require("../controllers/rideController");

router.post("/", rideController.createRide);
router.get("/", rideController.getAvailableRides);
router.post("/estimate-fare", rideController.calculateFareEstimation);
router.get("/driver/:driverId", rideController.getDriverRides);
router.get("/driver/:driverId/earnings", rideController.getDriverEarnings);
router.get("/:id", rideController.getRideById);
router.put("/:id/route", rideController.updateRideRoute);
router.put("/:id/start", rideController.startRide);
router.put("/:id/cancel", rideController.cancelRide);

module.exports = router;