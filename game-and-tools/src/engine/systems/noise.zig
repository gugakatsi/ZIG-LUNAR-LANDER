const std = @import("std");

pub const Noise2D = struct {
    pub fn hash2(x: i32, y: i32) f32 {
        var n: i32 = x *% 374761393 +% y *% 668265263;
        n = (n ^ (n >> 13)) *% 1274126177;
        n = n ^ (n >> 16);

        return @as(f32, @floatFromInt(n & 0x7fffffff)) / 2147483647.0;
    }

    pub fn smooth(t: f32) f32 {
        return t * t * (3.0 - 2.0 * t);
    }

    fn lerp(a: f32, b: f32, t: f32) f32 {
        return a + t * (b - a);
    }

    pub fn noise2d(x: f32, y: f32) f32 {
        const x0: i32 = @intFromFloat(@floor(x));
        const y0: i32 = @intFromFloat(@floor(y));
        const x1 = x0 + 1;
        const y1 = y0 + 1;

        const sx = Noise2D.smooth(x - @as(f32, @floatFromInt(x0)));
        const sy = Noise2D.smooth(y - @as(f32, @floatFromInt(y0)));

        const n00 = Noise2D.hash2(x0, y0);
        const n10 = Noise2D.hash2(x1, y0);
        const n01 = Noise2D.hash2(x0, y1);
        const n11 = Noise2D.hash2(x1, y1);

        const ix0 = Noise2D.lerp(n00, n10, sx);
        const ix1 = Noise2D.lerp(n01, n11, sx);

        return Noise2D.lerp(ix0, ix1, sy);
    }
};

test "hash2 is deterministic" {
    const a = Noise2D.hash2(10, 20);
    const b = Noise2D.hash2(10, 20);

    try std.testing.expectEqual(a, b);
}

test "hash2 output range" {
    var x: i32 = -50;
    while (x < 50) : (x += 1) {
        var y: i32 = -50;
        while (y < 50) : (y += 1) {
            const v = Noise2D.hash2(x, y);
            try std.testing.expect(v >= 0.0);
            try std.testing.expect(v <= 1.0);
        }
    }
}

test "smooth edge values" {
    try std.testing.expectApproxEqAbs(0.0, Noise2D.smooth(0.0), 0.00001);
    try std.testing.expectApproxEqAbs(1.0, Noise2D.smooth(1.0), 0.00001);
}

test "smooth is increasing" {
    var prev: f32 = Noise2D.smooth(0.0);

    var t: f32 = 0.01;
    while (t <= 1.0) : (t += 0.01) {
        const current = Noise2D.smooth(t);
        try std.testing.expect(current >= prev);
        prev = current;
    }
}

test "noise2d deterministic" {
    const a = Noise2D.noise2d(3.14, 7.25);
    const b = Noise2D.noise2d(3.14, 7.25);

    try std.testing.expectEqual(a, b);
}

test "noise2d output range" {
    var x: f32 = -5.0;
    while (x < 5.0) : (x += 0.25) {
        var y: f32 = -5.0;
        while (y < 5.0) : (y += 0.25) {
            const v = Noise2D.noise2d(x, y);
            try std.testing.expect(v >= 0.0);
            try std.testing.expect(v <= 1.0);
        }
    }
}

test "noise2d continuity" {
    const a = Noise2D.noise2d(10.0, 20.0);
    const b = Noise2D.noise2d(10.001, 20.001);

    const diff = @abs(a - b);

    try std.testing.expect(diff < 0.05);
}
