// Stage 3 (GOOD): Pure Zig `comptime` StateMachine DSL + Graph Invariant Validator!
// Zero macro language needed: Zig inspects the declarative Spec at compile time,
// rejects broken graphs (edges out of terminal states), and enforces every transition!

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
    // Validate graph invariants AT COMPILE TIME before any code runs!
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
            comptime {
                if (!std.mem.startsWith(u8, raw_id, "ord_")) {
                    @compileError("Order ID must start with 'ord_'");
                }
            }
            return .{ .id = raw_id };
        }
    };
}

fn validatedEndpoint(
    comptime url: []const u8,
    comptime port: u16,
    comptime api_key: []const u8,
) []const u8 {
    comptime {
        if (!std.mem.startsWith(u8, url, "https://")) {
            @compileError("Endpoint URL must use https://");
        }
        if (port < 1024) {
            @compileError("Port must be an unprivileged port (>= 1024)");
        }
        if (!std.mem.startsWith(u8, api_key, "sk_live_")) {
            @compileError("API key must start with 'sk_live_'");
        }
    }
    return url;
}

pub fn main() void {
    const Order = StateMachine(OrderSpec);
    const shipped = Order.start("ord_123")
        .transition(.paid)
        .transition(.shipped);

    const endpoint = validatedEndpoint("https://hooks.ubuntuhive.tech", 8443, "sk_live_ubuntu_2026");

    std.debug.print("[GOOD COMPTIME DSL] Shipped order: {s} | endpoint: {s}\n", .{ shipped.id, endpoint });
}
