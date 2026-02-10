// renderer.zig
// given struct (few predefined) renders shapes
const std = @import("std");
const rl = @import("raylib");

const rendererShapes = @import("./renderer-types.zig");
const errorManager = @import("../error-manager.zig");

pub const RendererRectangle = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    rotation: f32,
    thickness: usize = 1,
    color: rl.Color,
};

pub const RendererCircle = struct {
    x: f32,
    y: f32,
    r: f32,
    rotation: f32,
    filled: bool,
    thickness: i16 = 1,
    color: rl.Color,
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
    x: f32,
    y: f32,
    font: usize,
    fontSize: f32,
    rotation: f32,
    thickness: i16 = 1,
    color: rl.Color,
};

pub const RendererImage = struct {
    x: f32,
    y: f32,
    rotation: f32,
    thickness: i16 = 1,
    color: rl.Color,
};

pub const RendererTexture = struct {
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
    image: RendererImage,
    texture: RendererTexture,
};

pub const Renderer = struct {
    pub fn render(rData: RendererData) !void {
        switch (rData) {
            .rectangle => |rect| try renderRectangle(rect),
            .circle => |circ| try renderCircle(circ),
            .line => |line| try renderLine(line),
            .text => |text| try renderText(text),
            .image => |image| try renderImage(image),
            .texture => |texture| try renderTexture(texture),
        }
    }

    // ! will implement later do not touch
    pub fn renderRectangle() !void {
        rl.drawRectangle(screenWidth / 4 * 2 - 60, 100, 120, 60, .red);
        rl.drawRectangleGradientH(screenWidth / 4 * 2 - 90, 170, 180, 130, .maroon, .gold);
        rl.drawRectangleLines(screenWidth / 4 * 2 - 40, 320, 80, 60, .orange); // NOTE: Uses QUADS internally, not lines
    }

    pub fn renderCircle() !void {
        rl.drawCircle(screenWidth / 5, 120, 35, .dark_blue);
        rl.drawCircleGradient(screenWidth / 5, 220, 60, .green, .sky_blue);
        rl.drawCircleLines(screenWidth / 5, 340, 80, .dark_blue);
    }

    pub fn renderLine() !void {
        rl.drawLine(18, 42, screenWidth - 18, 42, .black);
    }

    pub fn renderText(text: RendererText) !void {
        rl.drawText(text.text, text.x, text.y, text.fontSize, text.color);
    }

    pub fn renderImage() !void {} // NO NEED

    pub fn renderTexture() !void {
        const texture = try rl.loadTextureFromImage(image); // !! need unloading as well
        rl.drawTexture(
            texture,
            screenWidth / 2 - @divFloor(texture.width, 2),
            screenHeight / 2 - @divFloor(texture.height, 2),
            Color.white,
        );
    }
};
