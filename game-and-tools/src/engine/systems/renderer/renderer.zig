// renderer.zig
// given struct (few predefined) renders shapes

// MISSING: 1. Transform system 2. Mini scene graph 3.
const std = @import("std");
const rl = @import("raylib");

const defaultColor = rl.Color{
    .r = 0,
    .g = 0,
    .b = 0,
    .a = 0,
};

const rendererShapes = @import("./renderer-types.zig");

pub const RectType = enum { DEFAULT, LINE, GRADIENT };

pub const CircleType = enum { DEFAULT, LINE, GRADIENT };

pub const RendererRectangle = struct {
    type: RectType = RectType.DEFAULT,
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    rotation: f32,
    thickness: usize = 1,
    color: rl.Color,
    color1: rl.Color = defaultColor,
};

pub const RendererCircle = struct {
    type: CircleType = CircleType.DEFAULT,
    x: f32,
    y: f32,
    r: f32,
    rotation: f32,
    filled: bool = false,
    thickness: i16 = 1,
    color: rl.Color,
    color1: rl.Color = defaultColor,
};

pub const RendererLine = struct {
    x1: f32,
    y1: f32,
    x2: f32,
    y2: f32,
    rotation: f32,
    thickness: i16 = 1,
    color: rl.Color,
};

pub const RendererText = struct {
    text: []const u8,
    x: f32,
    y: f32,
    font: ?rl.Font = null,
    fontSize: f32,
    rotation: f32,
    thickness: i16 = 1,
    color: rl.Color,
};

pub const RendererTexture = struct {
    texture: rl.Texture2D,
    x: f32,
    y: f32,
    rotation: f32,
    thickness: i16 = 1,
    color: rl.Color,
};

pub const RendererData = union(enum) {
    rectangle: RendererRectangle,
    circle: RendererCircle,
    line: RendererLine,
    text: RendererText,
    texture: RendererTexture,
};

pub const Renderer = struct {
    pub fn render(rData: *const RendererData) !void {
        switch (rData.*) {
            .rectangle => |*rect| try renderRectangle(rect),
            .circle => |*circ| try renderCircle(circ),
            .line => |*line| try renderLine(line),
            .text => |*text| try renderText(text),
            .texture => |*texture| try renderTexture(texture),
        }
    }

    // ! will implement later do not touch
    pub fn renderRectangle(rectangle: *const RendererRectangle) !void {
        switch (rectangle.type) {
            .DEFAULT => rl.drawRectangle(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color),
            .LINE => rl.drawRectangleLines(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color), // NOTE: Uses QUADS internally, not lines,
            .GRADIENT => rl.drawRectangleGradientH(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color, rectangle.color1),
        }
    }

    pub fn renderCircle(circle: *const RendererCircle) !void {
        switch (circle.type) {
            .DEFAULT => rl.drawCircle(circle.x, circle.y, circle.r, circle.color),
            .LINE => rl.drawCircleGradient(circle.x, circle.y, circle.r, circle.color, circle.color1), // NOTE: Uses QUADS internally, not lines,
            .GRADIENT => rl.drawCircleLines(circle.x, circle.y, circle.r, circle.color),
        }
    }

    pub fn renderLine(line: *const RendererLine) !void {
        rl.drawLine(line.x1, line.y1, line.x2, line.y2, line.color);
    }

    pub fn renderText(text: *const RendererText) !void {
        rl.drawText(text.text, text.x, text.y, text.fontSize, text.color);
    }

    pub fn renderTexture(textureData: *const RendererTexture) !void {
        rl.drawTexture(
            textureData.texture,
            textureData.x,
            textureData.y,
            textureData.color,
        );
    }
};
