// Stage 1A (IMPOSSIBLE TO COMPILE): Compiler rejects ID mix-ups & bad prefixes.

const std = @import("std");

const UserId = struct {
    raw: []const u8,

    pub fn literal(comptime raw: []const u8) UserId {
        comptime {
            if (!std.mem.startsWith(u8, raw, "user_")) {
                @compileError("UserId must start with 'user_'");
            }
        }
        return .{ .raw = raw };
    }
};

const OrderId = struct {
    raw: []const u8,

    pub fn literal(comptime raw: []const u8) OrderId {
        comptime {
            if (!std.mem.startsWith(u8, raw, "ord_")) {
                @compileError("OrderId must start with 'ord_'");
            }
        }
        return .{ .raw = raw };
    }
};

fn getUser(id: UserId) []const u8 {
    return id.raw;
}

pub fn main() void {
    const order_id = OrderId.literal("ord_123");

    // Compile Error 1: expected type 'UserId', found 'OrderId'
    _ = getUser(order_id);

    // Compile Error 2: @compileError("UserId must start with 'user_'")
    _ = UserId.literal("ord_999");
}
