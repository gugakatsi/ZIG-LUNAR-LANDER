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
    pub fn renderRectangle(rectangle: *const RendererRectangle, debugOverlay: bool) !void {
        switch (rectangle.type) {
            .DEFAULT => rl.drawRectangle(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color),
            .LINE => rl.drawRectangleLines(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color), // NOTE: Uses QUADS internally, not lines,
            .GRADIENT => rl.drawRectangleGradientH(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color, rectangle.color1),
        }
        if (debugOverlay) {
            // LEFT
            rl.drawCircle(rectangle.x, rectangle.y, 5, .green);
            rl.drawCircle(rectangle.x, rectangle.y - rectangle.h, 5, .green);
            // RIGHT
            rl.drawCircle(rectangle.x + rectangle.w, rectangle.y, 5, .green);
            rl.drawCircle(rectangle.x + rectangle.w, rectangle.y - rectangle.h, 5, .green);
        }
    }

    pub fn renderCircle(circle: *const RendererCircle, debugOverlay: bool) !void {
        switch (circle.type) {
            .DEFAULT => rl.drawCircle(circle.x, circle.y, circle.r, circle.color),
            .LINE => rl.drawCircleGradient(circle.x, circle.y, circle.r, circle.color, circle.color1), // NOTE: Uses QUADS internally, not lines,
            .GRADIENT => rl.drawCircleLines(circle.x, circle.y, circle.r, circle.color),
        }
        if (debugOverlay) {
            rl.drawCircle(circle.x, circle.y, 5, .green);
        }
    }

    pub fn renderLine(line: *const RendererLine, debugOverlay: bool) !void {
        rl.drawLine(line.x1, line.y1, line.x2, line.y2, line.color);
        if (debugOverlay) {
            rl.drawCircle(line.x1, line.y1, 5, .green);
            rl.drawCircle(line.x2, line.y2, 5, .green);
        }
    }

    pub fn renderText(text: *const RendererText, debugOverlay: bool) !void {
        rl.drawText(text.text, text.x, text.y, text.fontSize, text.color);
        if (debugOverlay) {
            rl.drawLine(text.x, text.y, text.x + 30, text.y.green);
        }
    }

    pub fn renderTexture(textureData: *const RendererTexture, debugOverlay: bool) !void {
        rl.drawTexture(
            textureData.texture,
            textureData.x,
            textureData.y,
            textureData.color,
        );
        if (debugOverlay) {
            rl.drawRectangle(textureData.x, textureData.y, 25, 25, .green);
        }
    }
};
