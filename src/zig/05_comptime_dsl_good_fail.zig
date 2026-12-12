// Stage 3 (IMPOSSIBLE TO COMPILE): Zig comptime DSL rejects illegal transitions
// AND broken graph definitions with custom `@compileError` diagnostics!

const std = @import("std");

const OrderSpec = struct {
    pub const State = enum { draft, paid, shipped, cancelled };
    pub const initial: State = .draft;
    pub const terminal = [_]State{ .shipped, .cancelled };
    pub const transitions = [_]struct { from: State, to: State }{
        .{ .from = .draft, .to = .paid },
        .{ .from = .draft, .to = .cancelled },
        .{ .from = .paid, .to = .shipped },
        .{ .from = .paid, .to = .cancelled },
    };
};

fn StateMachine(comptime Spec: type) type {
    comptime {
        for (Spec.transitions) |edge| {
            for (Spec.terminal) |term| {
                if (edge.from == term) {
                    @compileError("Invalid DSL graph: terminal state '" ++ @tagName(term) ++ "' cannot have outgoing transitions!");
                }
            }
        }
    }

    return struct {
        pub fn allow(comptime from: Spec.State, comptime to: Spec.State) bool {
            inline for (Spec.transitions) |edge| {
                if (edge.from == from and edge.to == to) return true;
            }
            return false;
        }

        pub fn Handle(comptime state: Spec.State) type {
            return struct {
                id: []const u8,

                pub fn transition(self: @This(), comptime next: Spec.State) Handle(next) {
                    comptime {
                        if (!allow(state, next)) {
                            @compileError("Illegal transition rejected at comptime: " ++ @tagName(state) ++ " -> " ++ @tagName(next));
                        }
                    }
                    return .{ .id = self.id };
                }
            };
        }

        pub fn start(comptime raw_id: []const u8) Handle(Spec.initial) {
            return .{ .id = raw_id };
        }
    };
}

pub fn main() void {
    const Order = StateMachine(OrderSpec);
    const shipped = Order.start("ord_123")
        .transition(.paid)
        .transition(.shipped);

    // Compile Error: @compileError("Illegal transition rejected at comptime: shipped -> cancelled")
    _ = shipped.transition(.cancelled);
}
