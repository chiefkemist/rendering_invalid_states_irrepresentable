// Stage 1B (GOOD): Zig tagged union makes "authenticated without token"
// structurally impossible to represent.

const std = @import("std");

const Session = union(enum) {
    anonymous,
    authenticated: struct {
        user_id: []const u8,
        session_token: []const u8,
    },
};

fn callProtectedApi(session: Session) void {
    switch (session) {
        .anonymous => std.debug.print("[GOOD] Rejected anonymous user\n", .{}),
        .authenticated => |a| std.debug.print(
            "[GOOD] Authorized {s} with Bearer {s}\n",
            .{ a.user_id, a.session_token },
        ),
    }
}

pub fn main() void {
    callProtectedApi(.anonymous);
    callProtectedApi(.{
        .authenticated = .{
            .user_id = "user_321",
            .session_token = "tok_9f8a7c",
        },
    });
}
