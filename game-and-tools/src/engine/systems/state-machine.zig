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

    handleEvent(self: *StateMachine, event: []u8) {
        // handle event
    }

    forceSetState(self: *StateMachine, scene: []u8) {

    }
};


// + debug logs
// + callback stuff in zig usually handled how