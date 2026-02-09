// shared-event.zig
// simple array holding (fire-forget) events, ability to fire event then somewhere process it
pub const SharedEvent = struct {
    currentEventIndex: i32 = 0,
    globalEventIndex: i32 = 0,
    currentEvents: []u8,
    allEvents: []u8,

    fireEvent(self: *SharedEvent, event: []u8) void {
        self.currentEventIndex++;
        self.globalEventIndex++;
        self.currentEventIndex.append(event);
        self.globalEventIndex.append(event);
    }

    popEvent(self: *SharedEvent) {
        self.currentEventIndex--;
        // pop with index or last element
    }

    allEventsFromIndex(self: *SharedEvent, index: i32) []u8 {

    }

};
