// res-manager.zig
// Load music and any other game related files (preload)
const std = @import("std");
const rl = @import("raylib");
const DebugOpts = @import("./debug/debug-options.zig").DebugOptions;
// const fsHelper = @import("../helpers/file-sys.zig");

pub fn ifFileExists(path: []const u8) !bool {
    var flag1 = true;
    std.fs.cwd().access(path, .{}) catch |err| {
        flag1 = if (err == error.FileNotFound) false else true;
    };
    return flag1;
}

pub const Sound = struct {
    name: i32,
    soundObj: rl.Sound,
    musicObj: rl.Music,
};

pub const Texture = struct {
    name: i32,
    textureObj: rl.Texture2D,
};

pub const Image = struct {
    name: i32,
    imageObj: rl.Image,
};

pub const Font = struct {
    name: i32,
    fontObj: rl.Font,
};

pub const ResManager = struct {
    debugOpts: DebugOpts = undefined,
    soundMap: std.AutoHashMap(i32, Sound) = undefined,
    imageMap: std.AutoHashMap(i32, Image) = undefined,
    fontMap: std.AutoHashMap(i32, Font) = undefined,
    textureMap: std.AutoHashMap(i32, Texture) = undefined,

    // pub fn loadFontsFromDir(dir: []u8) !void {}
    pub fn init(self: *ResManager, allocator: std.mem.Allocator, debugOpts: DebugOpts) void {
        self.debugOpts = debugOpts;
        self.soundMap = .init(allocator);
        self.imageMap = .init(allocator);
        self.fontMap = .init(allocator);
        self.textureMap = .init(allocator);
    }

    pub fn deinit(self: *ResManager) void {
        // unload sounds
        var itS = self.soundMap.iterator();
        while (itS.next()) |sound| {
            rl.unloadSound(sound.value_ptr.soundObj);
        }
        self.soundMap.deinit();

        // unload images
        var itI = self.imageMap.iterator();
        while (itI.next()) |image| {
            rl.unloadImage(image.value_ptr.imageObj);
        }
        self.imageMap.deinit();

        // unload fonts
        var itF = self.fontMap.iterator();
        while (itF.next()) |font| {
            rl.unloadFont(font.value_ptr.fontObj);
        }
        self.fontMap.deinit();

        // unload textures
        var itT = self.textureMap.iterator();
        while (itT.next()) |texture| {
            rl.unloadTexture(texture.value_ptr.textureObj);
        }
        self.fontMap.deinit();
    }

    pub fn loadFontAs(self: *ResManager, from: [:0]const u8, as: i32) !void {
        if (self.debugOpts.disableFont) {
            return;
        }
        const font: rl.Font = try rl.loadFont(from);
        try self.fontMap.put(as, Font{ .name = as, .fontObj = font });
    }

    // pub fn loadSoundFilesFromDir(dir: []u8) !void {}

    // pub fn loadSoundFiles(soundFiles: []u8) !void {}

    pub fn loadSoundFileAs(self: *ResManager, from: [:0]const u8, as: i32) !void {
        if (self.debugOpts.disableAudio) {
            return;
        }
        const sound: rl.Sound = try rl.loadSound(from);
        const music: rl.Music = try rl.loadMusicStream(from);
        try self.soundMap.put(as, Sound{ .name = as, .soundObj = sound, .musicObj = music });
    }

    // pub fn loadImageFilesFromDir(dir: []u8) !void {}

    // pub fn loadImageFiles(imageFiles: []u8) !void {}

    pub fn loadImagefileAs(self: *ResManager, from: [:0]const u8, as: i32) !void {
        if (self.debugOpts.disableImage) {
            return;
        }
        const image: rl.Image = try rl.loadImage(from);
        try self.imageMap.put(as, Image{ .name = as, .imageObj = image });
    }

    pub fn loadTextureAs(self: *ResManager, from: [:0]const u8, as: i32) !void {
        if (self.debugOpts.disableImage) {
            return;
        }
        const texture: rl.Texture = try rl.Texture.init(from);
        try self.textureMap.put(as, Texture{ .name = as, .textureObj = texture });
    }

    pub fn getFont(self: *ResManager, key: i32) ?Font {
        return self.fontMap.get(key);
    }

    pub fn getTexture(self: *ResManager, key: i32) ?Texture {
        return self.textureMap.get(key);
    }

    pub fn getSound(self: *ResManager, key: i32) ?Sound {
        return self.soundMap.get(key);
    }
};

// test "ResManager init and deinit works" {
//     const alloc = std.testing.allocator;
//     var rm: ResManager = undefined;

//     rm.init(alloc);

//     try std.testing.expectEqual(rm.soundMap.count(), 0);
//     try std.testing.expectEqual(rm.imageMap.count(), 0);
//     try std.testing.expectEqual(rm.fontMap.count(), 0);

//     rm.deinit();
// }

// test "ResManager loadFontAs adds font to map" {
//     const alloc = std.testing.allocator;
//     var rm: ResManager = undefined;
//     rm.init(alloc);

//     const dummy_font_path: []const u8 = "assets/fonts/test.ttf";
//     const font_key: i32 = 1; // numeric key for enum-like use

//     if (try ifFileExists(dummy_font_path)) {
//         try rm.loadFontAs(dummy_font_path, font_key);
//         try std.testing.expectEqual(rm.fontMap.count(), 1);

//         const found = rm.fontMap.get(font_key) orelse null;
//         try std.testing.expect(found != null);
//         try std.testing.expectEqual(found.?.name, font_key);
//     }

//     rm.deinit();
// }

// test "ResManager loadSoundFileAs adds sound to map" {
//     const alloc = std.testing.allocator;
//     var rm: ResManager = undefined;
//     rm.init(alloc);

//     const dummy_sound_path: []const u8 = "assets/sounds/test.wav";
//     const sound_key: i32 = 2;

//     if (try ifFileExists(dummy_sound_path)) {
//         try rm.loadSoundFileAs(dummy_sound_path, sound_key);
//         try std.testing.expectEqual(rm.soundMap.count(), 1);

//         const found = rm.soundMap.get(sound_key) orelse null;
//         try std.testing.expect(found != null);
//         try std.testing.expectEqual(found.?.name, sound_key);
//     }

//     rm.deinit();
// }

// test "ResManager loadImagefileAs adds image to map" {
//     const alloc = std.testing.allocator;
//     var rm: ResManager = undefined;
//     rm.init(alloc);

//     const dummy_image_path: []const u8 = "assets/images/test.png";
//     const image_key: i32 = 3;

//     if (try ifFileExists(dummy_image_path)) {
//         try rm.loadImagefileAs(dummy_image_path, image_key);
//         try std.testing.expectEqual(rm.imageMap.count(), 1);

//         const found = rm.imageMap.get(image_key) orelse null;
//         try std.testing.expect(found != null);
//         try std.testing.expectEqual(found.?.name, image_key);
//     }

//     rm.deinit();
// }
