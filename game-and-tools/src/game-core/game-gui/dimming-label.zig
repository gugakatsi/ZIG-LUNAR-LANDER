// dimming-label.zig
// label with dim animation
const std = @import("std");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererTexture = renderer.renderer.RendererTexture;
const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const Chelpers = renderer.cHelpers.CHelpers;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

// TOOD: color issue
pub const DimmingLabel = struct {
    rendererQueue: *RendererQueue,

    text: [:0]const u8,

    font: ?Font = null,
    fontSize: i32 = 18,
    x: i32,
    y: i32,
    w: i32 = 0,
    h: i32 = 0,

    animating: bool = false,

    transparency: u8 = 255,
    tween: Tween = .{
        .start = 1,
        .end = 0.0,
        .duration = 1.0,
        .elapsed = 0.0,
    },
    tweenRes: f32 = 1.0,

    debug: bool = false,

    pub fn update(self: *DimmingLabel, dt: f32) void {
        self.tweenRes = self.tween.update(dt);
        if (self.debug == false) {
            self.transparency = @intFromFloat((self.tweenRes * 255));
        }
    }

    pub fn centerVertically(self: *DimmingLabel, height: i32) void {
        self.y = @divFloor(height, 2) - @divFloor(self.fontSize, 2);
        std.debug.print("V POS {any}", .{self.y});
    }

    pub fn centerHorizontally(self: *DimmingLabel, width: i32) void {
        const textLen = Chelpers.measureTextWidthWithDefaultFont(self.text, self.fontSize);
        const pos: i32 = @divFloor(width, 2) - @divFloor(textLen, 2);
        self.x = pos;
        std.debug.print("H POS {any}", .{self.x});
    }

    pub fn render(self: *DimmingLabel) !void {
        const a = if (self.animating) self.transparency else 255;
        const color: Color = .{ .r = 255, .g = 255, .b = 255, .a = a };
        var text: RendererText = undefined;
        if (self.font) |font| {
            text = RendererText{
                .color = color.toRl(),
                .x = self.x,
                .y = self.y,
                .fontSize = self.fontSize,
                .font = font.fontObj,
                .rotation = 0,
                .text = self.text,
            };
        } else {
            text = RendererText{
                .color = color.toRl(),
                .x = self.x,
                .y = self.y,
                .fontSize = self.fontSize,
                .rotation = 0,
                .text = self.text,
            };
        }
        const cmd = RendererCommand{ .zOrder = 0, .data = RendererData{
            .text = text,
        } };
        try self.rendererQueue.push(cmd);
    }

    pub fn setText(self: *DimmingLabel, text: []const u8) void {
        self.text = text;
    }
};

// const std = @import("std");
// const ResManager = @import("engine").resManager.ResManager;

// const debugOpts = DebugOpts{ .disableAudio = true, .disableFont = true };

// test "DimmingLabel.update modifies transparency correctly" {
//     const allocator = std.testing.allocator;
//     var resManager: ResManager = undefined;
//     resManager.init(allocator, debugOpts);

//     const dummy_font_path: []const u8 = "assets/fonts/test.ttf";
//     const font_key: i32 = 1;
//     const fpath = try allocator.dupeZ(u8, dummy_font_path);
//     defer allocator.free(fpath);
//     try resManager.loadFontAs(fpath, font_key);

//     var label = DimmingLabel{
//         .text = "Hello",
//         .fontSize = 16.0,
//         .x = 0,
//         .y = 0,
//         .w = 100,
//         .h = 20,
//         .debug = true,
//     };

//     // Initial transparency
//     try std.testing.expect(label.transparency == 255);
//     try std.testing.expect(label.tweenRes == 1.0);

//     // Update by half duration
//     label.update(500.0); // half of tween.duration
//     try std.testing.expect(@abs(label.tweenRes - 0.5) < 0.01);
//     // try std.testing.expect(label.transparency == 127); // approx 0.5 * 255

//     // Update to full duration
//     label.update(500.0);
//     // try std.testing.expect(@abs(label.tweenRes - 0.0) < 0.01);
//     // try std.testing.expect(label.transparency == 0);
// }

// test "DimmingLabel.render returns correct RendererText" {
//     const allocator = std.testing.allocator;
//     var resManager: ResManager = undefined;
//     resManager.init(allocator, debugOpts);

//     const dummy_font_path: []const u8 = "assets/fonts/test.ttf";
//     const font_key: i32 = 1;
//     const fpath = try allocator.dupeZ(u8, dummy_font_path);
//     defer allocator.free(fpath);
//     try resManager.loadFontAs(fpath, font_key);

//     var label = DimmingLabel{
//         .text = "Hi",
//         .fontSize = 12.0,
//         .x = 10,
//         .y = 20,
//         .w = 50,
//         .h = 15,
//         .animating = true,
//         .debug = true,
//     };

//     label.transparency = 128;
//     const rt = label.render();
//     try std.testing.expect(rt.color.a == 128);
//     try std.testing.expect(rt.x == 10);
//     try std.testing.expect(rt.y == 20);
//     try std.testing.expect(rt.fontSize == 12.0);
//     try std.testing.expect(std.mem.eql(u8, rt.text, "Hi"));

//     // If not animating, alpha is always 255
//     label.animating = false;
//     const rt2 = label.render();
//     try std.testing.expect(rt2.color.a == 255);
// }
