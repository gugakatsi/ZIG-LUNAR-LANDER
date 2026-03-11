// camera-wrapper.zig
// Wraps raylib camera with easy api provides funcs

// MISSING: 1. follow
const rl = @import("raylib");
const transform = @import("./renderer/transform-system.zig");

pub const CameraConfig = struct {
    targetX: f32,
    targetY: f32,
    offsetY: f32,
    offsetX: f32,
    rotation: f32,
    zoom: f32,
};

pub const CameraWrapper = struct {
    camera: rl.Camera2D = undefined,
    config: CameraConfig = undefined,

    pub fn init(self: *CameraWrapper, config: CameraConfig) void {
        self.config = config;
        self.camera = rl.Camera2D{
            .target = .init(config.targetX, config.targetY),
            .offset = .init(config.offsetX, config.offsetY),
            .rotation = config.rotation,
            .zoom = config.zoom,
        };
    }

    pub fn unfollow(self: *CameraWrapper) void {
        self.camera.target = .init(self.config.targetX, self.config.targetY);
    }

    pub fn follow(self: *CameraWrapper, transform2d: transform.Transform) void {
        self.camera.target = .init(transform2d.xv, transform2d.yv);
    }

    pub fn zoom(self: *CameraWrapper, zoomScale: i32) void {
        self.camera.zoom = zoomScale;
        self.config.zoom = zoomScale;
    }

    pub fn rotate(self: *CameraWrapper, rotation: f32) void {
        self.camera.rotation = rotation;
        self.config.rotation = rotation;
    }

    pub fn begin(self: *CameraWrapper) void {
        // if (self.camera != undefined) |camera| {
        // }
        self.camera.begin();
    }

    pub fn end(self: *CameraWrapper) void {
        // if (self.camera != undefined) {
        // }
        self.camera.end();
    }
};
