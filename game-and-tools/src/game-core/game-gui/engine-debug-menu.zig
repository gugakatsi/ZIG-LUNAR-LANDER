// •	show_bounds
// •	show_centers
// •	show_velocity_vectors
// •	show_collision_shapes
// •	show_terrain_normals
// •	show_entity_ids
// •	wireframe_mode (later)

// or 

// 	•	show_fps
// •	show_frame_time
// •	show_draw_calls
// •	show_entity_count
// •	show_memory_usage (later)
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

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

pub const EngineDebugMenu = struct {
    x: f32,
    y: f32,

    showIds: bool,
    showColls: bool,
    showCenters: bool,
    showRenderBufferS: bool,
	showMemUsage: bool,

    showIdsLabel: DimmingLabel = undefined,
    idsBuffer: [64]u8,
    showCentersLabel: DimmingLabe = undefined,
    centersBuffer: [64]u8,
    showCollShapesLabel: DimmingLabel = undefined,
    collsBuffer: [64]u8,
    showRenderBufferStats: DimmingLabel = undefined,
    rendersBuffer: [64]u8,
	showMemoryUsage: DimmingLabel = undefined,
    memBuffer: [64]u8,

    pub fn init(self: *EngineDebugMenu) void {
        self.showIdsLabel = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 16,
            .text = "",
        };
        self.showCentersLabel = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 32,
            .text = "",
        };
        self.showCollShapesLabel = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 48,
            .text = "",
        };
        self.showRenderBufferStats = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 64,
            .text = "",
        };
		self.showMemoryUsage = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 80,
            .text = "",
        };

        self.refresh();
    }

    pub fn refresh(self: *EngineDebugMenu) void {
        const idsText = std.fmt.bufPrint(&self.idsBuffer, "SHOW_IDS: {}", .{self.showIds}) catch return;
        const centersText = std.fmt.bufPrint(&self.centersBuffer, "SHOW_CENTERS: {}", .{self.showCenters}) catch return;
        const collsText = std.fmt.bufPrint(&self.collsBuffer, "SHOW_COLLS: {}", .{self.showColls}) catch return;
        const rendersText = std.fmt.bufPrint(&self.rendersBuffer, "SHOW_RSTATS: {}", .{self.showRenderBufferS}) catch return;
		const memText = std.fmt.bufPrint(&self.memBuffer, "SHOW_MEM_USG: {}", .{self.showMemUsage}) catch return;

        self.showIdsLabel.text = idsText;
        self.showCentersLabel.text = centersText;
        self.showCollShapesLabel.text = collsText;
		self.showRenderBufferStats.text = rendersText;
        self.showMemoryUsage.text = memText;
    }

    pub fn render(self: *EngineDebugMenu) !void {
        try self.showIdsLabel.render();
        try self.showCentersLabel.render();
        try self.showCollShapesLabel.render();
        try self.showRenderBufferStats.render();
		try self.showMemoryUsage.render();
    }
};
