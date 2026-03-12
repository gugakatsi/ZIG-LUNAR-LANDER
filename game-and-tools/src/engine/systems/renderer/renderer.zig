// renderer.zig
// given struct (few predefined) renders shapes

// MISSING: 1. Transform system 2. Mini scene graph 3.
// TODO: fix renderId and also helper for strings needed frm another mdl
const std = @import("std");
const rl = @import("raylib");

const defaultColor = rl.Color{
    .r = 0,
    .g = 0,
    .b = 0,
    .a = 0,
};

const rendererShapes = @import("./renderer-types.zig");

pub const RectType = enum { DEFAULT, LINE, GRADIENT, VECTOR };

pub const CircleType = enum { DEFAULT, LINE, GRADIENT, VECTOR };

pub const LineType = enum { DEFAULT, VECTOR };

pub const RendererRectangle = struct {
    id: [:0]const u8 = "0",
    type: RectType = RectType.DEFAULT,
    // int32 rect
    x: i32 = 0,
    y: i32 = 0,
    w: i32 = 0,
    h: i32 = 0,
    rotation: i32 = 0,
    // f32 rect
    xv: f32 = 0.0,
    yv: f32 = 0.0,
    wv: f32 = 0.0,
    hv: f32 = 0.0,
    rotationV: f32 = 0.0,
    // default props
    thickness: i32 = 1,
    color: rl.Color,
    color1: rl.Color = defaultColor,
};

pub const RendererCircle = struct {
    id: [:0]const u8 = "0",
    type: CircleType = CircleType.DEFAULT,
    // i32 circle
    x: i32 = 0,
    y: i32 = 0,
    r: f32 = 0,
    rotation: i32 = 0,
    // f32 circle
    xv: f32 = 0.0,
    yv: f32 = 0.0,
    rv: f32 = 0.0,
    rotationV: f32 = 0.0,
    // default props
    filled: bool = false,
    thickness: i32 = 1,
    color: rl.Color,
    color1: rl.Color = defaultColor,
};

pub const RendererLine = struct {
    id: [:0]const u8 = "0",
    type: LineType = LineType.DEFAULT,
    // i32 line
    x1: i32 = 0,
    y1: i32 = 0,
    x2: i32 = 0,
    y2: i32 = 0,
    rotation: i32 = 0,
    // f32 line
    xv1: f32 = 0.0,
    yv1: f32 = 0.0,
    xv2: f32 = 0.0,
    yv2: f32 = 0.0,
    rotationV: f32 = 0.0,
    // default props
    thickness: i32 = 1,
    color: rl.Color,
};

pub const RendererText = struct {
    id: [:0]const u8 = "0",
    text: [:0]const u8,
    x: i32,
    y: i32,
    font: ?rl.Font = null,
    fontSize: i32,
    rotation: i32,
    thickness: i32 = 1,
    color: rl.Color,
};

pub const RendererTexture = struct {
    id: [:0]const u8 = "0",
    texture: rl.Texture2D,
    x: i32,
    y: i32,
    rotation: i32,
    thickness: i32 = 1,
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
    pub fn render(rData: *const RendererData, debugOverlay: bool) !void {
        switch (rData.*) {
            .rectangle => |*rect| try renderRectangle(rect, debugOverlay),
            .circle => |*circ| try renderCircle(circ, debugOverlay),
            .line => |*line| try renderLine(line, debugOverlay),
            .text => |*text| try renderText(text, debugOverlay),
            .texture => |*texture| try renderTexture(texture, debugOverlay),
        }
    }

    pub fn renderIdInMiddleOf(rData: *const RendererData) !void {
        switch (rData.*) {
            .line => |*line| {
                const midX = @divExact((line.x1 + line.x2), 2);
                const midY = @divExact((line.y1 + line.y2), 2);
                rl.drawText(line.id, midX, midY, 15, .red);
            },
            .circle => |*circle| {
                rl.drawText(circle.id, circle.x, circle.y, 15, .red);
            },
            .rectangle => |*rectangle| {
                rl.drawText(rectangle.id, @divExact(rectangle.x + rectangle.w, 2), @divExact(rectangle.y + rectangle.h, 2), 15, .red);
            },
            .text => |*text| {
                rl.drawText(text.id, text.x, text.y - 32, 15, .red);
            },
            .texture => |*texture| {
                rl.drawText(texture.id, texture.x, texture.y, 15, .red);
            },
        }
    }

    // ! will implement later do not touch
    pub fn renderRectangle(rectangle: *const RendererRectangle, debugOverlay: bool) !void {
        switch (rectangle.type) {
            .DEFAULT => rl.drawRectangle(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color),
            .LINE => rl.drawRectangleLines(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color), // NOTE: Uses QUADS internally, not lines,
            .GRADIENT => rl.drawRectangleGradientH(rectangle.x, rectangle.y, rectangle.w, rectangle.h, rectangle.color, rectangle.color1),
            .VECTOR => {
                const rect = rl.Rectangle{
                    .x = rectangle.xv,
                    .y = rectangle.yv,
                    .width = rectangle.wv,
                    .height = rectangle.hv,
                };
                const origin = rl.Vector2{
                    .x = 0,
                    .y = 0,
                };
                rl.drawRectanglePro(rect, origin, rectangle.rotationV, rectangle.color);
            },
        }
        if (debugOverlay == true) {
            // LEFT
            rl.drawCircle(rectangle.x, rectangle.y, 5, .green);
            rl.drawCircle(rectangle.x, rectangle.y - rectangle.h, 5, .green);
            // RIGHT
            rl.drawCircle(rectangle.x + rectangle.w, rectangle.y, 5, .red);
            rl.drawCircle(rectangle.x + rectangle.w, rectangle.y - rectangle.h, 5, .red);
            // ID LAST
            // try renderIdInMiddleOf(&RendererData{
            //     .rectangle = rectangle.*,
            // });
        }
    }

    pub fn renderCircle(circle: *const RendererCircle, debugOverlay: bool) !void {
        switch (circle.type) {
            .DEFAULT => rl.drawCircle(circle.x, circle.y, circle.r, circle.color),
            .LINE => rl.drawCircleGradient(circle.x, circle.y, circle.r, circle.color, circle.color1), // NOTE: Uses QUADS internally, not lines,
            .GRADIENT => rl.drawCircleLines(circle.x, circle.y, circle.r, circle.color),
            .VECTOR => {
                rl.drawCircleV(rl.Vector2{ .x = circle.xv, .y = circle.yv }, circle.rv, circle.color);
            },
        }
        // std.debug.print("DREW CIRCLE", .{});
        if (debugOverlay) {
            rl.drawCircle(circle.x, circle.y, 5, .green);
            // renderIdInMiddleOf(circle);
        }
    }

    pub fn renderLine(line: *const RendererLine, debugOverlay: bool) !void {
        switch (line.type) {
            .DEFAULT => rl.drawLine(line.x1, line.y1, line.x2, line.y2, line.color),
            .VECTOR => {
                rl.drawLineV(rl.Vector2{ .x = line.xv1, .y = line.yv1 }, rl.Vector2{ .x = line.xv2, .y = line.yv2 }, line.color);
            },
        }

        if (debugOverlay) {
            rl.drawCircle(line.x1, line.y1, 5, .green);
            rl.drawCircle(line.x2, line.y2, 5, .red);
            // rl.drawCircle(line.x2 + 5, line.y2, 5, .red);
            // renderIdInMiddleOf(line);
        }
    }

    pub fn renderText(text: *const RendererText, debugOverlay: bool) !void {
        if (text.font) |font| {
            rl.drawTextEx(font, text.text, rl.Vector2{
                .x = @as(f32, @floatFromInt(text.x)),
                .y = @as(f32, @floatFromInt(text.y)),
            }, @as(f32, @floatFromInt(text.fontSize)), 0, text.color);
        } else {
            rl.drawText(text.text, text.x, text.y, text.fontSize, text.color);
        }

        if (debugOverlay) {
            rl.drawLine(text.x, text.y, text.x + 30, text.y, .green);
            // renderIdInMiddleOf(text);
        }
    }

    pub fn renderTexture(textureData: *const RendererTexture, debugOverlay: bool) !void {
        // std.debug.print("TEXTURE {any}", .{tex})
        rl.drawTexture(
            textureData.texture,
            textureData.x,
            textureData.y,
            textureData.color,
        );
        if (debugOverlay) {
            rl.drawRectangle(textureData.x, textureData.y, 25, 25, .green);
            // renderIdInMiddleOf(textureData);
        }
    }
};
