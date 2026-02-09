// renderer.zig
// given struct (few predefined) renders shapes
const std = @import("std");
const rendererShapes = @import("./renderer-types.zig");
const errorManager = @import("../error-manager.zig");

pub const rendererRectangle = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    thickness: usize = 1,
    color: []u8,
};

pub const rendererCircle = struct {
    x: f32,
    y: f32,
    r: f32,
    filled: bool,
    thickness: i16 = 1,
    color: []u8,
};

pub const rendererLine = struct {
    x1: f32,
    y1: f32,
    x2: f32,
    y2: f32,
    thickness: i16 = 1,
    color: []u8,
};

pub const rendererData = union(enum) {
    rectangle: rendererRectangle,
    circle: rendererCircle,
    line: rendererLine,
};

pub const Renderer = struct {
    pub fn render(rData: rendererData) !void {
        switch (rData) {
            .rectangle => |rect| try renderRectangle(rect),
            .circle => |circ| try renderCircle(circ),
            .line => |line| try renderLine(line),
        }
    }

    // ! will implement later do not touch
    pub fn renderRectangle() !void {}

    pub fn renderCircle() !void {}

    pub fn renderLine() !void {}
};
