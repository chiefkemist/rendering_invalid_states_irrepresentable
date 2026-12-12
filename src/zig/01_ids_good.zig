// Stage 1A (GOOD): Nominal structs + comptime prefix validation.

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
    std.debug.print("[GOOD] Fetching user by UserId: {s}\n", .{id.raw});
    return "Ada Lovelace";
}

pub fn main() void {
    const user_id = UserId.literal("user_321");
    const order_id = OrderId.literal("ord_123");

    const name = getUser(user_id);
    std.debug.print("Loaded: {s} | Separate order: {s}\n", .{ name, order_id.raw });
}
