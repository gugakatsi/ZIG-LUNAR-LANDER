// audio-renderer.zig
// Play given sound thats all (loaded by res mananager)
const std = @import("std");
const ResManager = @import("./res-manager.zig");
const ErrorManager = @import("./error-manager.zig");
const rl = @import("raylib");

pub const AudioRenderer = struct {
    debug: bool = false,

    pub fn init(self: *AudioRenderer) void {
        if (self.debug == true) {
            return;
        }
        rl.initAudioDevice(); // Initialize audio device
    }

    pub fn deinit(self: *AudioRenderer) void {
        if (self.debug == true) {
            return;
        }
        rl.closeAudioDevice(); // Close audio device
    }

    pub fn playAudio(self: *AudioRenderer, audioAsset: ?ResManager.Sound) ErrorManager.ENGINE_AUDIO_ERRORS!void {
        if (self.debug == true) {
            return;
        }
        if (audioAsset == null) {
            return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
        }

        rl.playSound(audioAsset.?.soundObj);
        // rl.playAudioStream(audioAsset.?.soundObj.stream);
    }
};
