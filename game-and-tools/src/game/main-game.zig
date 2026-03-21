// Inits GameContext and GameManager
const GameContext = @import("./game-context.zig").GameContext;
const GameManager = @import("./game-manager.zig").GameManager;
const GameStates = @import("./scene-states.zig");

pub const MainGame = struct {
    gameManager: GameManager = undefined,
    gameCtx: GameContext = undefined,

    debugScene: bool = false,
    debugSceneName: []const u8 = undefined,

    pub fn init(self: *MainGame) !void {
        // Launch GameManager (Scenes)
        self.gameCtx = GameContext{};
        try self.gameCtx.init();

        const debugSceneState = if (self.debugScene) GameStates.getStateForSceneResolver(undefined, self.debugSceneName) else null;
        self.gameManager = GameManager{ .debugScene = false, .debugSceneState = debugSceneState };
        try self.gameManager.init(&self.gameCtx);
    }
};
