// Stage 3 (BAD): Runtime string transitions + unvalidated endpoint config.

const std = @import("std");

fn transition(_: []const u8, next: []const u8) []const u8 {
    return next;
}

pub fn main() void {
    const state = transition("Shipped", "Cancelled");
    const endpoint = "http://prod.internal:80";
    const api_key = "plain_bad_key";
    std.debug.print(
        "[BAD] Corrupted state: {s} | endpoint: {s} | key: {s}\n",
        .{ state, endpoint, api_key },
    );
}
