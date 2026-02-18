// Every event processing lives here
const std = @import("std");
const engine = @import("engine");

const EngineContext = engine.engineContext.EngineContext;
const SharedEventItem = engine.sharedEvent.SharedEventItem;

const GameEventsList = @import("./events-list.zig");

pub const GameEventsProcessor = struct {
    debugLog: std.ArrayList([]const u8),
    engineCtx: *const EngineContext,

    pub fn init(engineCtx: *EngineContext, allocator: std.mem.Allocator) !GameEventsProcessor {
        return GameEventsProcessor{
            .debugLog = .empty,
            .engineCtx = engineCtx,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *GameEventsProcessor) void {
        self.debugLog.deinit(self.allocator);
    }

    pub fn processEvents(self: *GameEventsProcessor) void {
        // process all collected events for this frame
        const event: ?SharedEventItem = self.engineCtx.*.sharedEvent.popEvent();
        while (event) : (event = self.engineCtx.*.sharedEvent.popEvent()) {
            if (std.mem.startsWith(u8, event.?.name, "SHIP")) {
                self.processShipEvent(event);
            }
        }
    }

    pub fn dismissEvents(self: *GameEventsProcessor) void {
        // dismiss all collected events in some case
        self.engineCtx.*.sharedEvent.clearCurrentEvents();
    }

    // GAME SPECIFIC
    pub fn processShipEvent(self: *GameEventsProcessor, event: SharedEventItem) void {
        const shipThrust = GameEventsList.gameEventToString(GameEventsList.shipEvents.SHIP_THRUST);
        const shipCrash = GameEventsList.gameEventToString(GameEventsList.shipEvents.SHIP_CRASH);
        const shipLand = GameEventsList.gameEventToString(GameEventsList.shipEvents.SHIP_LAND);

        if (std.mem.eql(u8, event.name, shipThrust)) {
            // play audio
            const thrustSound = self.engineCtx.*.resManager.soundMap.get(1);
            self.engineCtx.audio.playAudio(thrustSound);
        } else if (std.mem.eql(u8, event.name, shipCrash)) {
            // play audio
            const crashSound = self.engineCtx.*.resManager.soundMap.get(2);
            self.engineCtx.audio.playAudio(crashSound);
        } else if (std.mem.eql(u8, event.name, shipLand)) {
            // play audio
            const landSound = self.engineCtx.*.resManager.soundMap.get(3);
            self.engineCtx.audio.playAudio(landSound);
        }
    }
};
