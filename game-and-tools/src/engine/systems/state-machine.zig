const std = @import("std");

// Transition callbacks: 1. Callbacks 2. delta time for anims? 3. conditions? 4. Observilibilty?
pub const Transition = struct {
    event: []const u8,
    to: []const u8,
};

pub const State = struct {
    id: []const u8,
    transitions: []const Transition,
};

pub const StateMachine = struct {
    current: State,
    ctx: ?*anyopaque = null,

    getStateForId: ?*const fn (ctx: *anyopaque, id: []const u8) State = null,
    onStateChanged: ?*const fn (ctx: *anyopaque, from: State, to: State) void = null,

    pub fn init(self: *StateMachine, ptr: *anyopaque) void {
        self.ctx = ptr;
    }

    pub fn handleEvent(self: *StateMachine, event: []const u8) !void {
        for (self.current.transitions) |transition| {
            if (std.mem.eql(u8, transition.event, event)) {
                const old = self.current;

                const resolver = self.getStateForId orelse return error.NoResolver;
                const ctx = self.ctx orelse return error.NoContext;
                self.current = resolver(ctx, transition.to);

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

fn resolver1(ctx: *anyopaque, id: []const u8) State {
    _ = ctx;

    if (std.mem.eql(u8, id, "run")) {
        return State{
            .id = "run",
            .transitions = &[_]Transition{},
        };
    }

    if (std.mem.eql(u8, id, "idle")) {
        return State{
            .id = "idle",
            .transitions = &[_]Transition{},
        };
    }

    return State{
        .id = "unknown",
        .transitions = &[_]Transition{},
    };
}

test "state transition works" {
    const transitions = [_]Transition{
        .{ .event = "move", .to = "run" },
    };

    const idle = State{
        .id = "idle",
        .transitions = &transitions,
    };

    var ctx: u8 = 0;

    var sm = StateMachine{
        .current = idle,
        .ctx = &ctx,
        .getStateForId = resolver1,
    };

    try sm.handleEvent("move");

    try testing.expect(std.mem.eql(u8, sm.current.id, "run"));
}

test "invalid transition returns error" {
    const idle = State{
        .id = "idle",
        .transitions = &[_]Transition{},
    };

    var ctx: u8 = 0;

    var sm = StateMachine{
        .current = idle,
        .ctx = &ctx,
        .getStateForId = resolver1,
    };

    try testing.expectError(
        error.NoSuchTransition,
        sm.handleEvent("jump"),
    );
}

test "missing resolver returns error" {
    const transitions = [_]Transition{
        .{ .event = "move", .to = "run" },
    };

    const idle = State{
        .id = "idle",
        .transitions = &transitions,
    };

    var ctx: u8 = 0;

    var sm = StateMachine{
        .current = idle,
        .ctx = &ctx,
        .getStateForId = null,
    };

    try testing.expectError(
        error.NoResolver,
        sm.handleEvent("move"),
    );
}

test "missing context returns error" {
    const transitions = [_]Transition{
        .{ .event = "move", .to = "run" },
    };

    const idle = State{
        .id = "idle",
        .transitions = &transitions,
    };

    var sm = StateMachine{
        .current = idle,
        .ctx = null,
        .getStateForId = resolver1,
    };

    try testing.expectError(
        error.NoContext,
        sm.handleEvent("move"),
    );
}

test "forceSetState works" {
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
