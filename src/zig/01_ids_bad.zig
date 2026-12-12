// Stage 1A (BAD): Primitive obsession — UserId and OrderId are both `[]const u8`.
// Compiles cleanly even when we pass an OrderId to getUser()!

const std = @import("std");

fn getUser(id: []const u8) []const u8 {
    std.debug.print("[BAD] Fetching user by ID: {s}\n", .{id});
    return "Ada Lovelace";
}

pub fn main() void {
    const user_id: []const u8 = "user_321";
    const order_id: []const u8 = "ord_123";

    _ = getUser(user_id);
    _ = getUser(order_id); // BUG: compiles and runs with an OrderId!
}
