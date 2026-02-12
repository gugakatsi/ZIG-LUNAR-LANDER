// gui-render.zig
// wrapper around for raylib-gui
const std = @import("std");
const rl = @import("raylib");
const gui = @import("raygui");

const uiQueue = @import("./ui-event-queue.zig");

// Missing: !!! UiEventQueue to handle button clicks
const RayInputGuiData = struct {
    id: i32,
    rectangle: struct {
        x: f32,
        y: f32,
        w: f32,
        h: f32,
    },
    textBuffer: []u8,
    editMode: bool = true,
};

const RayLabelGuiData = struct {
    id: 32,
    rectangle: struct {
        x: f32,
        y: f32,
        w: f32,
        h: f32,
    },
    text: []const u8,
};

const RayButtonGuiData = struct {
    id: i32,
    rectangle: struct {
        x: f32,
        y: f32,
        w: f32,
        h: f32,
    },
    text: []const u8,
};

const InstantGui = union(enum) {
    label: RayLabelGuiData,
    input: RayInputGuiData,
    button: RayButtonGuiData,
};

// Icon
//  _ = rg.drawIcon(71, @intFromFloat(position.x + size.x - 20), @intFromFloat(position.y + size.y - 20), 1, rl.Color.gray); ???

pub const InstantGuiRenderer = struct {
    uiEventQueue: *uiQueue.UiEventQueue,

    pub fn init(self: *InstantGuiRenderer, uiEventQueue: *uiQueue.UiEventQueue) void {
        self.uiEventQueue = uiEventQueue;
    }

    pub fn renderInstantGui(self: *InstantGuiRenderer, guiData: *const InstantGui) !void {
        switch (guiData.*) {
            .label => |*label| renderRayLabelGui(label),
            .input => |*input| renderRayInputGui(input),
            .button => |*button| try self.renderRayButtonGui(button),
        }
    }

    pub fn renderRayInputGui(inputData: *const RayInputGuiData) void {
        // TEXT INPUT
        _ = gui.textBox(
            rl.Rectangle{ .x = inputData.rectangle.x, .y = inputData.rectangle.y, .width = inputData.rectangle.w, .height = inputData.rectangle.h },
            &inputData.textBuffer,
            inputData.textBuffer.len,
            inputData.editMode, // edit mode
        );
    }

    pub fn renderRayLabelGui(labelData: *const RayLabelGuiData) void {
        gui.label(
            rl.Rectangle{ .x = labelData.rectangle.x, .y = labelData.rectangle.y, .width = labelData.rectangle.w, .height = labelData.rectangle.h },
            labelData.text,
        );
    }

    pub fn renderRayButtonGui(
        self: *InstantGuiRenderer,
        buttonData: *const RayButtonGuiData,
    ) !void {
        if (gui.button(
            rl.Rectangle{
                .x = buttonData.rectangle.x,
                .y = buttonData.rectangle.y,
                .width = buttonData.rectangle.w,
                .height = buttonData.rectangle.h,
            },
            buttonData.text,
        )) {
            try self.uiEventQueue.push(.{ .id = buttonData.id, .event_type = uiQueue.UiEventType.button_clicked });
        }
    }
};
