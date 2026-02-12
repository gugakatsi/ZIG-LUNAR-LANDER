// state-machine.zig
// classic state-machine in zig transitions etc...
pub const Transition = struct {
    from: []u8,
    event: []u8,
    to: []u8,
};

pub const State = struct {
    id: []u8,
    transitions: []Transition,
};

pub const StateMachine = struct {
    current: State,

    pub fn handleEvent(self: *StateMachine, event: []u8) void {
        // handle event
    }

    pub fn forceSetState(self: *StateMachine, scene: []u8) void {}
};

// + debug logs
// + callback stuff in zig usually handled how
