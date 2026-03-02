const std = @import("std");
const rl = @import("raylib");

pub const Vec2 = extern struct {
    x: f32,
    y: f32,
};

pub const MathHelper = struct {
    // TODO FIX RANDOM RANGE
    pub fn randomFloatRange(min: f32, max: f32) !f32 {
        var prng: std.Random.DefaultPrng = .init(blk: {
            var seed: u64 = undefined;
            try std.posix.getrandom(std.mem.asBytes(&seed));
            break :blk seed;
        });
        const rand = prng.random();
        const randFloat = rand.float(f32);
        const result = randFloat * (max - min) + min;
        return result;
    }

    pub fn clamp(value: f32, from: f32, to: f32) f32 {
        return rl.math.clamp(value, from, to);
    }

    pub fn lerp(start: f32, end: f32, amount: f32) f32 {
        return rl.math.lerp(start, end, amount);
    }

    pub fn normalize(value: f32, start: f32, end: f32) f32 {
        return rl.math.normalize(value, start, end);
    }

    pub fn wrap(value: f32, min: f32, max: f32) f32 {
        return rl.math.wrap(value, min, max);
    }

    //Vec2Helper
    pub fn vec2RlVec(vec2: Vec2) rl.vec2 {
        return rl.vec2{
            .x = vec2.x,
            .y = vec2.y,
        };
    }

    // vec2Math
    pub fn vec2Zero() Vec2 {
        return Vec2{
            .x = 0.0,
            .y = 0.0,
        };
    }

    pub fn vec2One() Vec2 {
        return Vec2{
            .x = 1.0,
            .y = 1.0,
        };
    }

    pub fn vec2Add(vec1: Vec2, vec2: Vec2) Vec2 {
        const vec2Result: Vec2 = .{ .x = (vec1.x + vec2.x), .y = (vec1.y + vec2.y) };
        return vec2Result;
    }

    pub fn vec2AddValue(vec1: Vec2, add: f32) Vec2 {
        const vec2Result: Vec2 = .{ .x = (vec1.x + add), .y = (vec1.y + add) };
        return vec2Result;
    }

    pub fn vec2SubtractValue(vec1: Vec2, sub: f32) Vec2 {
        const vec2Result: Vec2 = .{ .x = (vec1.x - sub), .y = (vec1.y - sub) };
        return vec2Result;
    }

    pub fn vec2Length(vec1: Vec2) f32 {
        return std.math.sqrt((vec1.x * vec1.x) + (vec1.y * vec1.y));
    }

    pub fn vec2LengthSqr(vec1: Vec2) f32 {
        const result = (vec1.x * vec1.x) + (vec1.y * vec1.y);
        return result;
    }

    pub fn vec2DotProduct(vec1: Vec2, vec2: Vec2) f32 {
        const result = (vec1.x * vec2.x + vec1.y * vec2.y);
        return result;
    }

    pub fn vec2CrossProduct(vec1: Vec2, vec2: Vec2) f32 {
        const result = (vec1.x * vec2.y - vec1.y * vec2.x);
        return result;
    }

    pub fn vec2Distance(vec1: Vec2, vec2: Vec2) f32 {
        const result = std.math.sqrt((vec1.x - vec2.x) * (vec1.x - vec2.x) + (vec1.y - vec2.y) * (vec1.y - vec2.y));
        return result;
    }

    pub fn vec2DistanceSqr(vec1: Vec2, vec2: Vec2) f32 {
        const result = ((vec1.x - vec2.x) * (vec1.x - vec2.x) + (vec1.y - vec2.y) * (vec1.y - vec2.y));
        return result;
    }

    pub fn vec2Angle(vec1: Vec2, vec2: Vec2) f32 {
        const dot = vec1.x * vec2.x + vec1.y * vec2.y;
        const det = vec1.x * vec2.y - vec1.y * vec2.x;
        const result = std.math.atan2(det, dot);
        return result;
    }

    // MIGHT BE FIXME
    pub fn vec2LineAngle(start: Vec2, end: Vec2) f32 {
        const result = -std.math.atan2(end.y - start.y, end.x - start.x);
        return result;
    }

    pub fn vec2Scale(vec1: Vec2, scale: f32) Vec2 {
        const result: Vec2 = .{ .x = vec1.x * scale, .y = vec1.y * scale };
        return result;
    }

    pub fn vec2Multiply(vec1: Vec2, vec2: Vec2) Vec2 {
        const result: Vec2 = .{ .x = vec1.x * vec2.x, .y = vec1.y * vec2.y };
        return result;
    }

    pub fn vec2Negate(vec1: Vec2) Vec2 {
        const result: Vec2 = .{ .x = -vec1.x, .y = -vec1.y };
        return result;
    }

    pub fn vec2Divide(vec1: Vec2, vec2: Vec2) Vec2 {
        const result: Vec2 = .{ .x = vec1.x / vec2.x, .y = vec1.y / vec2.y };
        return result;
    }

    pub fn vec2Normalize(vec1: Vec2) Vec2 {
        var result: Vec2 = .{
            .x = 0,
            .y = 0,
        };
        const length = std.math.sqrt((vec1.x * vec1.x) + (vec1.y * vec1.y));
        if (length > 0) {
            const ilen = 1.0 / length;
            result.x = vec1.x * ilen;
            result.y = vec1.y * ilen;
        }
        return result;
    }

    // TODO: Needs matrix todo
    // pub fn vec2Transform(vec1: Vec2, matrix: Vec2) Vec2 {
    //     var result: Vec2 = .{
    //         .x = 0,
    //         .y = 0
    //     };
    //     const x = vec1.x;
    //     const y = vec1.y;
    //     const z = 0;
    //     result.x =
    // }

    pub fn vec2Lerp(vec1: Vec2, vec2: Vec2, amount: f32) Vec2 {
        var result: Vec2 = .{
            .x = 0,
            .y = 0,
        };

        result.x = vec1.x + amount * (vec2.x - vec1.x);
        result.y = vec1.y + amount * (vec2.y - vec1.y);

        return result;
    }

    pub fn vec2Reflect(vec1: Vec2, normal: Vec2) Vec2 {
        var result: Vec2 = .{
            .x = 0,
            .y = 0,
        };
        const dotProd = ((vec1.x * normal.x) + (vec1.y * normal.y));

        result.x = vec1.x - (2.0 * normal.x) * dotProd;
        result.y = vec1.y - (2.0 * normal.y) * dotProd;

        return result;
    }

    pub fn vec2Min(vec1: Vec2, vec2: Vec2) Vec2 {
        var result: Vec2 = .{ .x = 0, .y = 0 };

        result.x = @min(vec1.x, vec2.x);
        result.y = @min(vec1.y, vec2.y);

        return result;
    }

    pub fn vec2Max(vec1: Vec2, vec2: Vec2) Vec2 {
        var result: Vec2 = .{
            .x = 0,
            .y = 0,
        };

        result.x = @max(vec1.x, vec2.x);
        result.y = @max(vec1.y, vec2.y);

        return result;
    }

    pub fn vec2Rotate(vec1: Vec2, angle: f32) Vec2 {
        var result: Vec2 = .{ .x = 0, .y = 0 };

        const cosres = std.math.cos(angle);
        const sinres = std.math.sin(angle);

        result.x = vec1.x * cosres - vec1.y * sinres;
        result.y = vec1.x * sinres + vec1.y * cosres;

        return result;
    }

    pub fn vec2MoveTowards(vec1: Vec2, target: Vec2, maxDistance: f32) Vec2 {
        var result: Vec2 = .{ .x = 0, .y = 0 };

        const dx = target.x - vec1.x;
        const dy = target.y - vec1.y;
        const value = (dx * dx) + (dy * dy);

        if ((value == 0) or ((maxDistance >= 0) and (value <= maxDistance * maxDistance))) return target;

        const dist = std.math.sqrt(value);

        result.x = vec1.x + dx / dist * maxDistance;
        result.y = vec1.y + dy / dist * maxDistance;

        return result;
    }

    pub fn vec2Invert(vec1: Vec2) Vec2 {
        const result: Vec2 = .{ .x = 1.0 / vec1.x, .y = 1.0 / vec1.y };
        return result;
    }

    pub fn vec2Clamp(vec1: Vec2, min: Vec2, max: Vec2) Vec2 {
        var result: Vec2 = .{ .x = 0, .y = 0 };

        result.x = @min(max.x, @max(min.x, vec1.x));
        result.y = @min(max.y, @max(min.y, vec1.y));

        return result;
    }

    pub fn vec2ClampValue(vec1: Vec2, min: f32, max: f32) Vec2 {
        var result: Vec2 = vec1;

        var length = (vec1.x * vec1.x) + (vec1.y * vec1.y);
        if (length > 0.0) {
            length = std.math.sqrt(length);

            var scale: f32 = 1.0; // By default, 1 as the neutral element.
            if (length < min) {
                scale = min / length;
            } else if (length > max) {
                scale = max / length;
            }

            result.x = vec1.x * scale;
            result.y = vec1.y * scale;
        }

        return result;
    }

    pub fn vec2Equals(vec1: Vec2, vec2: Vec2) bool {
        const eps: f32 = 0.000001;

        return std.math.approxEqAbs(f32, vec1.x, vec2.x, eps) and std.math.approxEqAbs(f32, vec1.y, vec2.y, eps);
    }

    // TODO
    // pub fn vec2Refract(vec1: Vec2, vec2: Vec2) Vec2 {}
};

const testing = std.testing;

fn expectVec2Equal(a: Vec2, b: Vec2) !void {
    try testing.expect(MathHelper.vec2Equals(a, b));
}

fn expectFloatApprox(a: f32, b: f32) !void {
    try testing.expect(std.math.approxEqAbs(f32, a, b, 0.00001));
}

test "vec2Zero" {
    const v = MathHelper.vec2Zero();
    try expectVec2Equal(v, .{ .x = 0, .y = 0 });
}

test "vec2One" {
    const v = MathHelper.vec2One();
    try expectVec2Equal(v, .{ .x = 1, .y = 1 });
}

test "vec2Add" {
    const a = Vec2{ .x = 1, .y = 2 };
    const b = Vec2{ .x = 3, .y = 4 };

    const result = MathHelper.vec2Add(a, b);

    try expectVec2Equal(result, .{ .x = 4, .y = 6 });
}

test "vec2Length" {
    const v = Vec2{ .x = 3, .y = 4 };
    const len = MathHelper.vec2Length(v);
    try expectFloatApprox(len, 5.0);
}

test "vec2DotProduct" {
    const a = Vec2{ .x = 1, .y = 2 };
    const b = Vec2{ .x = 3, .y = 4 };

    const dot = MathHelper.vec2DotProduct(a, b);
    try expectFloatApprox(dot, 11.0); // 1*3 + 2*4
}

test "vec2Distance" {
    const a = Vec2{ .x = 0, .y = 0 };
    const b = Vec2{ .x = 3, .y = 4 };

    const dist = MathHelper.vec2Distance(a, b);
    try expectFloatApprox(dist, 5.0);
}

test "vec2Normalize" {
    const v = Vec2{ .x = 3, .y = 4 };
    const n = MathHelper.vec2Normalize(v);

    try expectFloatApprox(MathHelper.vec2Length(n), 1.0);
}

test "vec2Reflect" {
    const v = Vec2{ .x = 1, .y = -1 };
    const normal = Vec2{ .x = 0, .y = 1 };

    const r = MathHelper.vec2Reflect(v, normal);

    try expectVec2Equal(r, .{ .x = 1, .y = 1 });
}

test "vec2Rotate 90 degrees" {
    const v = Vec2{ .x = 1, .y = 0 };

    const rotated = MathHelper.vec2Rotate(v, std.math.pi / 2.0);

    try expectFloatApprox(rotated.x, 0.0);
    try expectFloatApprox(rotated.y, 1.0);
}

test "vec2MoveTowards limited" {
    const start = Vec2{ .x = 0, .y = 0 };
    const target = Vec2{ .x = 10, .y = 0 };

    const moved = MathHelper.vec2MoveTowards(start, target, 5);

    try expectVec2Equal(moved, .{ .x = 5, .y = 0 });
}

test "normalize zero vector" {
    const v = Vec2{ .x = 0, .y = 0 };
    const n = MathHelper.vec2Normalize(v);
    try expectVec2Equal(n, .{ .x = 0, .y = 0 });
}

test "vec2DistanceSqr basic" {
    const a = Vec2{ .x = 0, .y = 0 };
    const b = Vec2{ .x = 3, .y = 4 };

    const dist_sqr = MathHelper.vec2DistanceSqr(a, b);
    try expectFloatApprox(dist_sqr, 25.0);
}

test "vec2Normalize zero vector" {
    const v = Vec2{ .x = 0, .y = 0 };
    const n = MathHelper.vec2Normalize(v);

    try expectVec2Equal(n, .{ .x = 0, .y = 0 });
}

test "vec2DotProduct orthogonal" {
    const a = Vec2{ .x = 1, .y = 0 };
    const b = Vec2{ .x = 0, .y = 1 };

    const dot = MathHelper.vec2DotProduct(a, b);
    try expectFloatApprox(dot, 0.0);
}

test "vec2CrossProduct orientation" {
    const right = Vec2{ .x = 1, .y = 0 };
    const up = Vec2{ .x = 0, .y = 1 };

    const cross = MathHelper.vec2CrossProduct(right, up);
    try expectFloatApprox(cross, 1.0);
}

test "vec2Angle opposite" {
    const a = Vec2{ .x = 1, .y = 0 };
    const b = Vec2{ .x = -1, .y = 0 };

    const angle = MathHelper.vec2Angle(a, b);
    try expectFloatApprox(angle, std.math.pi);
}

test "vec2Rotate full circle" {
    const v = Vec2{ .x = 2, .y = 3 };

    const rotated = MathHelper.vec2Rotate(v, std.math.pi * 2.0);

    try expectFloatApprox(rotated.x, v.x);
    try expectFloatApprox(rotated.y, v.y);
}

test "vec2MoveTowards no overshoot" {
    const start = Vec2{ .x = 0, .y = 0 };
    const target = Vec2{ .x = 3, .y = 0 };

    const moved = MathHelper.vec2MoveTowards(start, target, 10);

    try expectVec2Equal(moved, target);
}

test "vec2ClampValue below min" {
    const v = Vec2{ .x = 1, .y = 0 };

    const result = MathHelper.vec2ClampValue(v, 5, 10);

    try expectFloatApprox(MathHelper.vec2Length(result), 5);
}

test "vec2ClampValue above max" {
    const v = Vec2{ .x = 10, .y = 0 };

    const result = MathHelper.vec2ClampValue(v, 1, 5);

    try expectFloatApprox(MathHelper.vec2Length(result), 5);
}

test "vec2Reflect non normalized normal" {
    const v = Vec2{ .x = 0, .y = -1 };
    const normal = Vec2{ .x = 0, .y = 2 }; // not normalized

    const r = MathHelper.vec2Reflect(v, normal);

    // This will only be correct if normal is normalized.
    // Good to know your function assumes normalized normals.
    try testing.expect(!std.math.isNan(r.x));
}

test "vec2Invert zero component" {
    const v = Vec2{ .x = 1, .y = 0 };
    const result = MathHelper.vec2Invert(v);

    try testing.expect(std.math.isInf(result.y));
}

test "vec2Length large values" {
    const v = Vec2{ .x = 1000000, .y = 1000000 };
    const len = MathHelper.vec2Length(v);

    try testing.expect(len > 0);
}
