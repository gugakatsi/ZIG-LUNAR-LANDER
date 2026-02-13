const std = @import("std");

// Transition callbacks: 1. Callbacks 2. delta time for anims? 3. conditions? 4. Observilibilty?
pub const Transition = struct {
    from: State,
    event: []const u8,
    to: State,
};

pub const State = struct {
    id: []const u8,
    transitions: []const Transition,
};

pub const StateMachine = struct {
    current: State,
    ctx: ?*anyopaque = null,
    onStateChanged: ?*const fn (ctx: *anyopaque, from: State, to: State) void = null,

    pub fn init(self: *StateMachine, ptr: *anyopaque) void {
        self.ctx = ptr;
    }

    pub fn handleEvent(self: *StateMachine, event: []const u8) !void {
        for (self.current.transitions) |transition| {
            if (std.mem.eql(u8, transition.event, event)) {
                const old = self.current;
                self.current = transition.to;

                if (self.onStateChanged) |cb| {
                    cb(self.ctx.?, old, self.current);
                }

                return;
            }
        }
        return error.NoSuchTransition;
    }

    pub fn forceSetState(self: *StateMachine, state: State) void {
        const old = self.current;
        self.current = state;

        if (self.onStateChanged) |cb| {
            cb(self.ctx.?, old, self.current);
        }
    }
};

// + debug logs
// + callback stuff in zig usually handled how
const testing = std.testing;

test "state transition works" {
    const idle = State{
        .id = "idle",
        .transitions = &[_]Transition{},
    };

    const run = State{
        .id = "run",
        .transitions = &[_]Transition{},
    };

    const transitions = [_]Transition{
        .{
            .from = idle,
            .event = "move",
            .to = run,
        },
    };

    const idle_with_transition = State{
        .id = "idle",
        .transitions = &transitions,
    };

    var sm = StateMachine{
        .current = idle_with_transition,
    };

    try sm.handleEvent("move");

    try testing.expect(std.mem.eql(u8, sm.current.id, "run"));
}

test "invalid transition returns error" {
    const idle = State{
        .id = "idle",
        .transitions = &[_]Transition{},
    };

    var sm = StateMachine{
        .current = idle,
    };

    try testing.expectError(
        error.NoSuchTransition,
        sm.handleEvent("jump"),
    );
}

test "force set state works" {
    const a = State{
        .id = "A",
        .transitions = &[_]Transition{},
    };

    const b = State{
        .id = "B",
        .transitions = &[_]Transition{},
    };

    var sm = StateMachine{
        .current = a,
    };

    sm.forceSetState(b);

    try testing.expect(std.mem.eql(u8, sm.current.id, "B"));
}
