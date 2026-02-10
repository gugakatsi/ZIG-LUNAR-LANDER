// audio-renderer.zig
// Play given sound thats all (loaded by res mananager)
const ResManager = @import("./res-manager.zig");
const rl = @import("raylib");

pub const AudioRenderer = struct {
    pub fn playAudio(audioAsset: ResManager.Sound) !void {
        rl.playSound(audioAsset.soundObj);
    }
};
