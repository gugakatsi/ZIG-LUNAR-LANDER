// ship-engine.zig
// ship engine, velocity, thrust, rotation speed n stuff exposed for updating etc... takes initial x, y -> opts like rotation etc take effect on this!
const engine = @import("engine");
const MathHelper = engine.math.MathHelper;

const std = @import("std");

// TODO: 1. thurst more sexy
pub const ShipEngine = struct {
    x: f32 = 0.0,
    y: f32 = 0.0,

    velX: f32 = 0.0,
    velY: f32 = 0.0,

    maxHSpeed: f32 = 200.0,
    maxVSpeed: f32 = 200.0,

    currentVSpeed: f32 = 0,
    currentHSpeed: f32 = 0,

    currentRotationAngle: f32 = 0,
    rotationSpeed: f32 = 90,
    maxRotation: f32 = 90,

    thrustPower: f32 = 28,

    fuelEnabled: bool = false,
    fuel: f32 = -1,
    fuelTick: f32 = 1.0,

    maxThrustAnimValue: f32 = 10.0,
    minThrustAnimValue: f32 = 0.0,
    thrustAnimationValue: f32 = 0.0,

    pub fn init(self: *ShipEngine, startX: f32, startY: f32) void {
        self.x = startX;
        self.y = startY;

        // self.velY = 12.0;
    }

    pub fn update(self: *ShipEngine, dt: f32) void {
        // Clamp speeds
        self.velX = MathHelper.clamp(self.velX, -self.maxHSpeed, self.maxHSpeed);
        self.velY = MathHelper.clamp(self.velY, -self.maxVSpeed, self.maxVSpeed);

        // // gravity
        // self.velY = self.velY - (12.0 * dt);

        // Integrate
        self.x += self.velX * dt;
        self.y += self.velY * dt;

        // animation
        if (self.thrustAnimationValue > self.minThrustAnimValue) self.thrustAnimationValue = MathHelper.lerp(self.thrustAnimationValue, self.minThrustAnimValue, dt);
        if (self.thrustAnimationValue < self.minThrustAnimValue) self.thrustAnimationValue = self.minThrustAnimValue;

        std.debug.print("THRUST ANIM VALIE {any}", .{self.thrustAnimationValue});
    }

    pub fn reset(self: *ShipEngine) void {
        self.velX = 0;
        self.velY = 0;
        self.currentRotationAngle = 0;
        self.thrustAnimationValue = 0;
    }

    pub fn rotate(self: *ShipEngine, dir: f32, dt: f32) void {
        self.currentRotationAngle += dir * self.rotationSpeed * dt;
        self.currentRotationAngle = MathHelper.clamp(
            self.currentRotationAngle,
            -self.maxRotation,
            self.maxRotation,
        );
    }

    pub fn thrust(self: *ShipEngine, dt: f32) void {
        const radians = std.math.degreesToRadians(self.currentRotationAngle);

        if (self.fuelEnabled and self.fuel < 0) {
            return;
        }

        const dirX = std.math.sin(radians);
        const dirY = -std.math.cos(radians);

        self.velX += dirX * self.thrustPower * dt;
        self.velY += dirY * self.thrustPower * dt;

        // Thrust anim
        if (self.thrustAnimationValue <= self.maxThrustAnimValue) self.thrustAnimationValue = MathHelper.lerp(self.thrustAnimationValue, self.maxThrustAnimValue, dt);

        if (self.fuelEnabled) {
            self.fuel -= self.fuelTick;
        }
    }
};

const expect = std.testing.expect;
const expectApproxEqAbs = std.testing.expectApproxEqAbs;

test "init sets position" {
    var ship = ShipEngine{
        .x = 0,
        .y = 0,
        .velX = 0,
        .velY = 0,
    };

    ship.init(100, 200);

    try expect(ship.x == 100);
    try expect(ship.y == 200);
}

test "velocity is clamped in update" {
    var ship = ShipEngine{
        .x = 0,
        .y = 0,
        .velX = 500,
        .velY = -500,
    };

    ship.update(1.0);

    try expect(ship.velX == 200.0);
    try expect(ship.velY == -200.0);
}

test "position integrates with velocity" {
    var ship = ShipEngine{
        .x = 0,
        .y = 0,
        .velX = 10,
        .velY = -20,
    };

    ship.update(2.0);

    try expectApproxEqAbs(20.0, ship.x, 0.0001);
    try expectApproxEqAbs(-40.0, ship.y, 0.0001);
}

test "rotation is clamped to +90" {
    var ship = ShipEngine{
        .x = 0,
        .y = 0,
        .velX = 0,
        .velY = 0,
    };

    ship.rotate(1, 10.0); // very large dt

    try expect(ship.currentRotationAngle == 90.0);
}

test "rotation is clamped to -90" {
    var ship = ShipEngine{
        .x = 0,
        .y = 0,
        .velX = 0,
        .velY = 0,
    };

    ship.rotate(-1, 10.0);

    try expect(ship.currentRotationAngle == -90.0);
}

test "thrust at 0 degrees increases velX" {
    var ship = ShipEngine{
        .x = 0,
        .y = 0,
        .velX = 0,
        .velY = 0,
    };

    ship.currentRotationAngle = 0;
    ship.thrust(1.0);

    try expectApproxEqAbs(300.0, ship.velX, 0.001);
    try expectApproxEqAbs(0.0, ship.velY, 0.001);
}

test "thrust at 90 degrees increases upward velocity" {
    var ship = ShipEngine{
        .x = 0,
        .y = 0,
        .velX = 0,
        .velY = 0,
    };

    ship.currentRotationAngle = 90;
    ship.thrust(1.0);

    try expectApproxEqAbs(0.0, ship.velX, 0.001);
    try expectApproxEqAbs(-300.0, ship.velY, 0.001);
}

test "thrust at -90 degrees increases downward velocity" {
    var ship = ShipEngine{
        .x = 0,
        .y = 0,
        .velX = 0,
        .velY = 0,
    };

    ship.currentRotationAngle = -90;
    ship.thrust(1.0);

    try expectApproxEqAbs(0.0, ship.velX, 0.001);
    try expectApproxEqAbs(300.0, ship.velY, 0.001);
}
