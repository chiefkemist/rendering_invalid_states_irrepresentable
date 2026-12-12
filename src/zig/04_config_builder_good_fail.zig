// Stage 2B (IMPOSSIBLE TO COMPILE): Half-initialized Config rejected by `@compileError`!

const AppConfig = struct {
    host: []const u8,
    api_key: []const u8,
    timeout_sec: u64,
};

fn ConfigBuilder(comptime has_host: bool, comptime has_api_key: bool) type {
    return struct {
        const Self = @This();
        _host: []const u8 = "",
        _api_key: []const u8 = "",
        _timeout_sec: u64 = 30,

        pub fn host(self: Self, h: []const u8) ConfigBuilder(true, has_api_key) {
            return .{ ._host = h, ._api_key = self._api_key, ._timeout_sec = self._timeout_sec };
        }

        pub fn timeout(self: Self, seconds: u64) Self {
            var next = self;
            next._timeout_sec = seconds;
            return next;
        }

        pub fn build(self: Self) AppConfig {
            comptime {
                if (!has_host) @compileError("Cannot build Config: missing required 'host'");
                if (!has_api_key) @compileError("Cannot build Config: missing required 'api_key'");
            }
            return .{
                .host = self._host,
                .api_key = self._api_key,
                .timeout_sec = self._timeout_sec,
            };
        }
    };
}

pub fn main() void {
    // Compile Error: @compileError("Cannot build Config: missing required 'api_key'")
    const partial = (ConfigBuilder(false, false){})
        .host("https://api.ubuntuhive.tech")
        .timeout(10)
        .build();
    _ = partial;
}
