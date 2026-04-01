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

    pub fn updateMusicStream(self: *AudioRenderer, audioAsset: ?ResManager.Sound) ErrorManager.ENGINE_AUDIO_ERRORS!void {
        if (self.debug == true) {
            return;
        }
        if (audioAsset == null) {
            return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
        }

        rl.updateMusicStream(audioAsset.?.musicObj);
    }

    pub fn playMusic(self: *AudioRenderer, audioAsset: ?ResManager.Sound) ErrorManager.ENGINE_AUDIO_ERRORS!void {
        if (self.debug == true) {
            return;
        }
        if (audioAsset == null) {
            return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
        }

        if (audioAsset) |audio| {
            const music = audio.musicObj;
            // music.looping = true;
            // audioAsset.?.musicObj.looping = true;
            rl.playMusicStream(music);
        }
        // rl.playAudioStream(audioAsset.?.soundObj.stream);
    }

    pub fn seekMusic(self: *AudioRenderer, audioAsset: ?ResManager.Sound, from: f32) ErrorManager.ENGINE_AUDIO_ERRORS!void {
        if (self.debug == true) {
            return;
        }
        if (audioAsset == null) {
            return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
        }

        if (audioAsset) |audio| {
            const music = audio.musicObj;
            // music.looping = true;
            rl.seekMusicStream(music, from);
            // audioAsset.?.musicObj.looping = true;
            // rl.playMusicStream(music);
        }
        // rl.playAudioStream(audioAsset.?.soundObj.stream);
    }

    pub fn getMusicTimePlayed(self: *AudioRenderer, audioAsset: ?ResManager.Sound) ErrorManager.ENGINE_AUDIO_ERRORS!f32 {
        if (self.debug == true) {
            return 0.0;
        }

        if (audioAsset) |audio| {
            const music = audio.musicObj;
            // music.looping = true;
            return rl.getMusicTimePlayed(music);
            // audioAsset.?.musicObj.looping = true;
            // rl.playMusicStream(music);
        }
        // rl.playAudioStream(audioAsset.?.soundObj.stream);
        return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
    }

    pub fn getMusicTimeLength(self: *AudioRenderer, audioAsset: ?ResManager.Sound) ErrorManager.ENGINE_AUDIO_ERRORS!f32 {
        if (self.debug == true) {
            return 0.0;
        }

        if (audioAsset) |audio| {
            const music = audio.musicObj;
            // music.looping = true;
            return rl.getMusicTimeLength(music);
            // audioAsset.?.musicObj.looping = true;
            // rl.playMusicStream(music);
        }
        // rl.playAudioStream(audioAsset.?.soundObj.stream);
        return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
    }

    pub fn stopMusic(self: *AudioRenderer, audioAsset: ?ResManager.Sound) ErrorManager.ENGINE_AUDIO_ERRORS!void {
        if (self.debug == true) {
            return;
        }
        if (audioAsset == null) {
            return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
        }

        rl.stopMusicStream(audioAsset.?.musicObj);
        // rl.playAudioStream(audioAsset.?.soundObj.stream);
    }

    pub fn setMusicVolume(self: *AudioRenderer, audioAsset: ?ResManager.Sound, volume: f32) ErrorManager.ENGINE_AUDIO_ERRORS!void {
        if (self.debug == true) {
            return;
        }
        if (audioAsset == null) {
            return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
        }

        rl.setMusicVolume(audioAsset.?.musicObj, volume);
        // rl.playAudioStream(audioAsset.?.soundObj.stream);
    }

    pub fn setMusicPitch(self: *AudioRenderer, audioAsset: ?ResManager.Sound, pitch: f32) ErrorManager.ENGINE_AUDIO_ERRORS!void {
        if (self.debug == true) {
            return;
        }
        if (audioAsset == null) {
            return ErrorManager.ENGINE_AUDIO_ERRORS.SOUND_NOT_FOUND;
        }

        rl.setMusicPitch(audioAsset.?.musicObj, pitch);
        // rl.playAudioStream(audioAsset.?.soundObj.stream);
    }
};
