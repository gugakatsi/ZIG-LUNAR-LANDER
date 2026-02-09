// res-manager.zig
// Load music and any other game related files (preload)
pub const ResManager = struct {
    pub fn loadFontsFromDir(dir: []u8) !void {}

    pub fn loadFontAs(from: []u8, as: []u8) !void {}

    pub fn loadSoundFilesFromDir(dir: []u8) !void {}

    pub fn loadSoundFiles(soundFiles: []u8) !void {}

    pub fn loadSoundFileAs(from: []u8, as: []u8) !void {}

    pub fn loadImageFilesFromDir(dir: []u8) !void {}

    pub fn loadImageFiles(imageFiles: []u8) !void {}

    pub fn loadImagefileAs(from: []u8, as: []u8) !void {}
};
