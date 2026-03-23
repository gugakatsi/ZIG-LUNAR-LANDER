// physics.zig
// Gravity and collision checker for nowconst std = @import("std");
const std = @import("std");

const renderer = @import("renderer/renderer.zig");
const RendererQueue = @import("./renderer/renderer-queue.zig").RendererQueue;
const RendererCommand = @import("./renderer/renderer-queue.zig").RenderCommand;
const RendererData = @import("./renderer/renderer.zig").RendererData;
const RenderCircle = @import("./renderer/renderer.zig").RendererCircle;
const Color = @import("./color.zig").Color;

const trnsfrm = @import("./renderer/transform-system.zig");
const mathHelper = @import("./math-helper.zig");
const Vec2 = mathHelper.Vec2;

pub const CollPoint = struct { coords: Vec2, w: f32 = 0, h: f32 = 0, localX: f32 = 0.0, localY: f32 = 0.0 };

pub const Coll_Shape_Points = struct {
    allocator: std.mem.Allocator,
    rendererQueue: *RendererQueue,

    points: std.ArrayList(CollPoint) = .empty,
    w: f32 = 0,
    h: f32 = 0,

    debugColor: Color = Color{
        .r = 255,
        .g = 0,
        .b = 0,
        .a = 255,
    },
    debug: bool = false,

    pub fn init(self: *Coll_Shape_Points, allocator: std.mem.Allocator) void {
        self.allocator = allocator;
        self.points = .empty;
    }

    pub fn deinit(self: *Coll_Shape_Points) void {
        self.points.deinit(self.allocator);
    }

    pub fn appendPoint(self: *Coll_Shape_Points, point: CollPoint) !void {
        try self.points.append(self.allocator, point);
    }

    pub fn updateCoords(self: *Coll_Shape_Points, offsetX: f32, offsetY: f32) void {
        for (self.points.items) |*p| {
            p.coords.x = p.coords.x + offsetX;
            p.coords.y = p.coords.y + offsetY;
        }
    }

    pub fn render(self: *Coll_Shape_Points) !void {
        if (self.debug) {
            for (self.points.items) |*point| {
                const cmd = RendererCommand{
                    .data = RendererData{ .circle = RenderCircle{ .type = renderer.CircleType.VECTOR, .xv = point.coords.x, .yv = point.coords.y, .color = self.debugColor.toRl(), .rv = 5 } },
                    .zOrder = 0,
                };
                try self.rendererQueue.push(cmd);
            }
        }
    }
};

pub const Coll_Shape_Rectangle = struct {
    coords: Vec2,
    w: f32,
    h: f32,
};

pub const Coll_Shape_Line = struct {
    coords1: Vec2,
    coords2: Vec2,
    thickness: f32 = 0,

    pub fn update(self: *Coll_Shape_Line, offsetX: f32, offsetY: f32) void {
        self.x1 = self.x1 + offsetX;
        self.y1 = self.y1 + offsetY;
        self.x2 = self.x2 + offsetX;
        self.y2 = self.y2 + offsetY;
    }
};

pub const Coll_Shape_Circle = struct {
    coords: Vec2,
    r: f32,
};

pub const Coll_Shape = union(enum) { rectangle: Coll_Shape_Rectangle, points: Coll_Shape_Points, line: Coll_Shape_Line, circle: Coll_Shape_Circle };

//
//

pub const SimplePhysics = struct {
    gravityRate: f32 = 50.0,

    pub fn setGravity(self: *SimplePhysics, value: f32) void {
        self.gravityRate = value;
    }

    pub fn pointCollisionChecker(col1: *const Coll_Shape, col2: *const Coll_Shape) bool {
        if ((col1.* == .point) and (col2.* == .line)) {
            return SimplePhysics.pointsVsLine(col1, col2);
        }
        return false;
    }

    // pub fn aabbCollisionChecker(self: *SimplePhysics, col1: Coll_Shape, col2: Coll_Shape, transform: trnsfrm.Transform) void {}

    // pub fn rectVsRect() void {}

    // pub fn pointVsRect() void {}

    //  1. Line as vector AB
    //  2. Project point P on AB
    //  3. Clamp projection on segment
    //  4. measure distance from P to closest point on segmenta
    //  5. Compare with coll radius

    // FIXME: can be extended by returning contact points
    pub fn pointsVsLine(points: *const Coll_Shape_Points, line: Coll_Shape_Line) bool {
        for (points.points.items) |p| {
            if (SimplePhysics.pointVsLine(&p, line)) {
                return true;
            }
        }
        return false;
    }

    pub fn pointVsLine(point: *const CollPoint, line: Coll_Shape_Line) bool {
        const px = point.coords.x;
        const py = point.coords.y;

        const x1 = line.coords1.x;
        const y1 = line.coords1.y;
        const x2 = line.coords2.x;
        const y2 = line.coords2.y;

        const dx = x2 - x1;
        const dy = y2 - y1;

        const len_sqr = dx * dx + dy * dy;
        if (len_sqr == 0) {
            const dist_x = px - x1;
            const dist_y = py - y1;
            const dist_sqr = dist_x * dist_x + dist_y * dist_y;
            return dist_sqr <= line.thickness * line.thickness;
        }

        var t = ((px - x1) * dx + (py - y1) * dy) / len_sqr;
        if (t < 0) t = 0;
        if (t > 1) t = 1;

        const closest_x = x1 + t * dx;
        const closest_y = y1 + t * dy;

        const dist_x = px - closest_x;
        const dist_y = py - closest_y;
        const dist_sqr = dist_x * dist_x + dist_y * dist_y;

        const radius = if (line.thickness > 0) line.thickness else 5.0;
        return dist_sqr <= radius * radius;
    }

    pub fn applyGravity(self: *SimplePhysics, vy: *f32, dt: f32) !void {
        vy.* = vy.* + (self.gravityRate * dt);
    }
};

const MHelper: mathHelper.MathHelper = .{};

test "pointVsLine detects collision on line" {
    const line = Coll_Shape_Line{
        .coords1 = .{ .x = 0, .y = 0 },
        .coords2 = .{ .x = 10, .y = 0 },
    };

    const point_on_line = CollPoint{ .coords = .{ .x = 5, .y = 0 } };
    const point_off_line = CollPoint{ .coords = .{ .x = 5, .y = 1 } };

    try std.testing.expect(SimplePhysics.pointVsLine(&point_on_line, &line) == true);
    try std.testing.expect(SimplePhysics.pointVsLine(&point_off_line, &line) == false);
}

test "pointsVsLine detects collision if any point hits line" {
    const line = Coll_Shape_Line{
        .coords1 = .{ .x = 0, .y = 0 },
        .coords2 = .{ .x = 10, .y = 0 },
    };

    const points = [_]CollPoint{
        .{ .coords = .{ .x = 1, .y = 1 } },
        .{ .coords = .{ .x = 5, .y = 0 } },
        .{ .coords = .{ .x = 3, .y = 2 } },
    };

    const shape = Coll_Shape_Points{ .points = &points };

    try std.testing.expect(SimplePhysics.pointsVsLine(&shape, &line) == true);
}

test "pointsVsLine returns false if no points hit line" {
    const line = Coll_Shape_Line{
        .coords1 = .{ .x = 0, .y = 0 },
        .coords2 = .{ .x = 10, .y = 0 },
    };

    const points: [3]CollPoint = .{
        .{ .coords = .{ .x = 1, .y = 1 } },
        .{ .coords = .{ .x = 5, .y = 1 } },
        .{ .coords = .{ .x = 3, .y = 2 } },
    };

    const shape = Coll_Shape_Points{ .points = points[0..] };

    try std.testing.expect(SimplePhysics.pointsVsLine(&shape, &line) == false);
}

test "applyGravity updates velocity correctly" {
    var phys: SimplePhysics = .{};
    phys.setGravity(9.81);

    var vy: f32 = 0;
    try phys.applyGravity(&vy, 1.0); // dt = 1 second
    try std.testing.expect(@abs(vy - 9.81) < 0.0001);

    try phys.applyGravity(&vy, 0.5); // dt = 0.5 seconds
    try std.testing.expect(@abs(vy - 4.905) < 0.0001);
}
