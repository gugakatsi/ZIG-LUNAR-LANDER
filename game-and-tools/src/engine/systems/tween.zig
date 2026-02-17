const std = @import("std");
const testing = std.testing;

const mathHelper = @import("./math-helper.zig");

pub const Tween = struct {
    start: f32,
    end: f32,
    duration: f32,
    elapsed: f32,
    loop: bool = false,

    onFinish: ?*const fn () void = null,

    pub fn update(self: *Tween, dt: f32) f32 {
        self.elapsed += dt;
        const t: f32 = @mod(self.elapsed, self.duration) / self.duration;
        return mathHelper.MathHelper.lerp(self.start, self.end, t);
    }

    pub fn isFinished(self: *Tween) bool {
        return self.elapsed >= self.duration;
    }
};

fn approxEqual(a: f32, b: f32) bool {
    return @abs(a - b) < 0.0001;
}

test "tween basic interpolation at half duration" {
    var tween = Tween{
        .start = 0.0,
        .end = 10.0,
        .duration = 2.0,
        .elapsed = 0.0,
    };

    const value = tween.update(1.0); // half duration
    try testing.expect(approxEqual(value, 5.0));
}

test "tween wraps correctly after full duration" {
    var tween = Tween{
        .start = 0.0,
        .end = 10.0,
        .duration = 2.0,
        .elapsed = 0.0,
    };

    _ = tween.update(2.0); // exactly full duration

    // After wrapping, t = 0
    const value = tween.update(0.0);
    try testing.expect(approxEqual(value, 0.0));
}

test "tween accumulates elapsed correctly" {
    var tween = Tween{
        .start = 0.0,
        .end = 100.0,
        .duration = 4.0,
        .elapsed = 0.0,
    };

    _ = tween.update(1.0);
    const value = tween.update(1.0);

    // 2 / 4 = 0.5
    try testing.expect(approxEqual(value, 50.0));
}

test "tween handles dt larger than duration" {
    var tween = Tween{
        .start = 0.0,
        .end = 20.0,
        .duration = 2.0,
        .elapsed = 0.0,
    };

    const value = tween.update(5.0);

    // 5 mod 2 = 1 → 1 / 2 = 0.5
    try testing.expect(approxEqual(value, 10.0));
}

test "isFinished returns true after duration exceeded" {
    var tween = Tween{
        .start = 0.0,
        .end = 10.0,
        .duration = 2.0,
        .elapsed = 0.0,
    };

    _ = tween.update(2.5);
    try testing.expect(tween.isFinished());
}
