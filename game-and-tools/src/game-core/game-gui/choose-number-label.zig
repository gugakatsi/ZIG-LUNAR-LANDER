// ingame-icon-label.zig
// label with image icon on the left
const std = @import("std");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererTexture = renderer.renderer.RendererTexture;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const ResManager = renderer.resManager;

const EngineContext = @import("engine").engineContext.EngineContext;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const InGameIcon = @import("./icons.zig").InGameIcon;
const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

// Chelper
const CHelpers = renderer.cHelpers.CHelpers;

const RayKey = renderer.inputManager.RayKey;

pub const ChooseNumberLabel = struct {
    rendererQueue: *RendererQueue,

    value: i32,
    dec: i32,
    inc: i32,

    engineCtx: *const EngineContext,

    transform: Transform,
    w: i32,
    h: i32,

    upArrowTexture: ResManager.Texture,
    downArrowTexture: ResManager.Texture,

    title: [:0]const u8,
    titleLen: i32 = 0,
    margin: i32 = 32,
    titleColor: Color,
    iconColor: Color,
    fontSize: i32 = 30,
    text: DimmingLabel = undefined,
    leftIcon: InGameIcon = undefined,
    rightIcon: InGameIcon = undefined,

    font: ?ResManager.Font = undefined,

    animating: bool,

    pub fn init(self: *ChooseNumberLabel, engineCtx: *const EngineContext) void {
        self.engineCtx = engineCtx;
        self.leftIcon = InGameIcon{ .rendererQueue = self.rendererQueue, .transform = Transform{
            .x = self.transform.x,
            .y = self.transform.y,
            .rotation = 0,
            .scale = undefined,
        }, .w = self.w - 8, .h = self.h - 8, .color = self.iconColor, .texture = self.upArrowTexture };
        self.text = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .font = self.font,
            .text = self.title,
            .fontSize = self.fontSize,
            .x = self.transform.x + self.leftIcon.texture.textureObj.width + self.margin,
            .y = self.transform.y + @divFloor(self.leftIcon.texture.textureObj.height, 3),
            .w = 50,
            .h = 15,
            .animating = self.animating,
            .debug = false,
        };
        const titleU: [:0]const u8 = CHelpers.rlFormatStrInt(self.value);
        self.titleLen = CHelpers.measureTextWidthWithDefaultFont(titleU, self.fontSize);
        self.rightIcon = InGameIcon{ .rendererQueue = self.rendererQueue, .transform = Transform{
            .x = self.text.x + self.titleLen + self.margin,
            .y = self.transform.y,
            .rotation = 0,
            .scale = undefined,
        }, .w = self.w - 8, .h = self.h - 8, .color = self.iconColor, .texture = self.downArrowTexture };
    }

    pub fn deinit(self: *ChooseNumberLabel) void {
        _ = self;
    }

    pub fn centerVertically(self: *ChooseNumberLabel, height: i32) void {
        const pos = @divFloor(height, 2) - @divFloor(self.leftIcon.texture.textureObj.width, 2);
        self.transform.y = pos;
    }

    pub fn centerHorizontally(self: *ChooseNumberLabel, width: i32) void {
        const textLen = CHelpers.measureTextWidthWithDefaultFont(self.title, self.fontSize);
        const pos: i32 = @divFloor(width, 2) - @divFloor(textLen, 2) - self.leftIcon.texture.textureObj.width - self.margin;
        self.transform.x = pos;
    }

    pub fn refreshTitle(self: *ChooseNumberLabel) void {
        const newTitle = CHelpers.rlFormatStrInt(self.value);
        self.text.text = newTitle;
    }

    pub fn update(self: *ChooseNumberLabel, dt: f32) !void {
        _ = dt;
        if (self.engineCtx.inputManager.isKeyPressed(RayKey.getKeyUp())) {
            self.value = self.value + self.inc;
            self.refreshTitle();
        } else if (self.engineCtx.inputManager.isKeyPressed(RayKey.getKeyDown())) {
            self.value = self.value - self.dec;
            self.refreshTitle();
        }
    }

    pub fn render(self: *ChooseNumberLabel) !void {
        try self.leftIcon.render();
        try self.text.render();
        try self.rightIcon.render();
    }
};
