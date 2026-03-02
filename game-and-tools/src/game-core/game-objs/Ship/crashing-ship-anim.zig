// crash-ship-anim.zig
// spawns and animates ship animation from given position with vector direction and time
const std = @import("std");
const renderer = @import("engine");
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererLine = renderer.renderer.RendererLine;

const MathHelper = renderer.math.MathHelper;
const Vec2 = renderer.math.Vec2;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const EngineContext = @import("engine").engineContext.EngineContext;
const SimplePhysics = renderer.physics;
const InputManager = renderer.inputManager.InputManager;

const ship = @import("./ship.zig");
const Ship = ship.Ship;
const ShipLeg = ship.ShipLeg;
const ShipBody = ship.ShipBody;
const ShipConnector = ship.ShipConnector;

const ShipEngine = @import("./ship-engine.zig").ShipEngine;

pub const CrashTransform = struct {
    rotation: f32,
    engine: *ShipEngine,
};

pub const CrashShipAnim = struct {
    ship: *Ship,

    bodyCrash: CrashTransform,
    leg1Crash: CrashTransform,
    leg2Crash: CrashTransform,
    connectorCrash: CrashTransform,

    pub fn init(self: *CrashShipAnim) void {
        _ = self;
    }

    pub fn update(self: *CrashShipAnim, dt: f32) void {
        self.bodyCrash.engine.update(dt);
        self.leg1Crash.engine.update(dt);
        self.leg2Crash.engine.update(dt);
        self.connectorCrash.engine.update(dt);
    }

    pub fn render(self: *CrashShipAnim) void {
        _ = self;
    }
};

// From x,y, collisionVector -> animate crashing of ship
// 1. Given last ship Dir and x,y
// 2. Do random angle oopposite vectors of dir and x,y
// 3. Give high acceleration/speed
