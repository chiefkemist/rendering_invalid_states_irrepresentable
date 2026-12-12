// Stage 2B (GOOD): Zig `comptime` TypeState Builder.
// Parameterized bool flags track required fields; `.build()` uses `@compileError`!

const std = @import("std");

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

        pub fn apiKey(self: Self, k: []const u8) ConfigBuilder(has_host, true) {
            return .{ ._host = self._host, ._api_key = k, ._timeout_sec = self._timeout_sec };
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
    const cfg1 = (ConfigBuilder(false, false){})
        .host("https://api.ubuntuhive.tech")
        .apiKey("sk_live_abc123")
        .timeout(15)
        .build();

    const cfg2 = (ConfigBuilder(false, false){})
        .apiKey("sk_live_xyz789")
        .host("https://edge.ubuntuhive.tech")
        .build();

    std.debug.print("[GOOD] cfg1: {s} ({s}, {d}s)\n", .{ cfg1.host, cfg1.api_key, cfg1.timeout_sec });
    std.debug.print("[GOOD] cfg2: {s} ({s}, {d}s)\n", .{ cfg2.host, cfg2.api_key, cfg2.timeout_sec });
}
