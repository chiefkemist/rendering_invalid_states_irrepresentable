// Stage 1B (BAD): Loose boolean + optional fields allow an impossible state:
// a user marked `authenticated` with NO session token!

const std = @import("std");

const Session = struct {
    is_authenticated: bool,
    user_id: ?[]const u8 = null,
    session_token: ?[]const u8 = null,
};

fn callProtectedApi(session: Session) void {
    if (!session.is_authenticated) {
        std.debug.print("[BAD] Rejected anonymous user\n", .{});
        return;
    }
    const uid = session.user_id orelse "MISSING_USER";
    const tok = session.session_token orelse "MISSING_TOKEN";
    std.debug.print("[BAD] Authorized {s} with header: Bearer {s}\n", .{ uid, tok });
}

pub fn main() void {
    // Impossible state compiles with zero errors:
    const broken = Session{ .is_authenticated = true };
    callProtectedApi(broken);
}
