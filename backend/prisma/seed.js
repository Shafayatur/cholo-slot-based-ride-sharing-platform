const { PrismaClient } = require("@prisma/client");

const prisma = new PrismaClient();

async function main() {
    try {
        // Clear existing data
        await prisma.booking.deleteMany({});
        await prisma.bookingRequest.deleteMany({});
        await prisma.ride.deleteMany({});
        await prisma.user.deleteMany({});

        // Create test driver user
        const driver = await prisma.user.create({
            data: {
                name: "Ahmed Khan",
                email: "driver@example.com",
                role: "driver",
            },
        });

        // Create test passenger user
        const passenger = await prisma.user.create({
            data: {
                name: "Fatima Hassan",
                email: "passenger@example.com",
                role: "passenger",
            },
        });

        // Create sample rides
        const now = new Date();
        const tomorrow = new Date(now);
        tomorrow.setDate(tomorrow.getDate() + 1);

        const rides = await Promise.all([
            prisma.ride.create({
                data: {
                    driverId: driver.id,
                    origin: "Downtown Campus",
                    destination: "Airport",
                    originLat: 24.7136,
                    originLng: 46.6753,
                    destinationLat: 24.9756,
                    destinationLng: 46.8988,
                    routeDistanceKm: 35,
                    routeDurationMin: 45,
                    departureTime: new Date(tomorrow.getTime() + 2 * 60 * 60 * 1000), // 2 hours from now
                    seats: 4,
                    estimatedMinEarning: 150,
                    estimatedMaxEarning: 200,
                },
            }),
            prisma.ride.create({
                data: {
                    driverId: driver.id,
                    origin: "King Abdullah Road",
                    destination: "Central Station",
                    originLat: 24.7649,
                    originLng: 46.6992,
                    destinationLat: 24.7533,
                    destinationLng: 46.7123,
                    routeDistanceKm: 8,
                    routeDurationMin: 15,
                    departureTime: new Date(tomorrow.getTime() + 1 * 60 * 60 * 1000), // 1 hour from now
                    seats: 5,
                    estimatedMinEarning: 60,
                    estimatedMaxEarning: 100,
                },
            }),
            prisma.ride.create({
                data: {
                    driverId: driver.id,
                    origin: "Business District",
                    destination: "Shopping Center",
                    originLat: 24.8,
                    originLng: 46.7,
                    destinationLat: 24.73,
                    destinationLng: 46.68,
                    routeDistanceKm: 12,
                    routeDurationMin: 25,
                    departureTime: new Date(tomorrow.getTime() + 3 * 60 * 60 * 1000), // 3 hours from now
                    seats: 3,
                    estimatedMinEarning: 80,
                    estimatedMaxEarning: 130,
                },
            }),
        ]);

        console.log(`✅ Database seeded successfully!`);
        console.log(`   - Created 1 driver user: ${driver.name}`);
        console.log(`   - Created 1 passenger user: ${passenger.name}`);
        console.log(`   - Created ${rides.length} sample rides`);
    } catch (error) {
        console.error("Error seeding database:", error);
        throw error;
    } finally {
        await prisma.$disconnect();
    }
}

main();
