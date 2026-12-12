// Stage 1B (IMPOSSIBLE TO COMPILE): Authenticated payload requires session_token.

const Session = union(enum) {
    anonymous,
    authenticated: struct {
        user_id: []const u8,
        session_token: []const u8,
    },
};

pub fn main() void {
    // Compile Error: missing struct field: session_token
    const broken: Session = .{
        .authenticated = .{
            .user_id = "user_321",
        },
    };
    _ = broken;
}
