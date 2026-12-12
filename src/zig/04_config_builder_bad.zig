// Stage 2B (BAD): Classic Builder — compiles cleanly with missing required fields
// and fails at runtime with an error.

const std = @import("std");

const AppConfig = struct {
    host: []const u8,
    api_key: []const u8,
    timeout_sec: u64,
};

const ConfigBuilder = struct {
    _host: ?[]const u8 = null,
    _api_key: ?[]const u8 = null,
    _timeout_sec: u64 = 30,

    pub fn timeout(self: ConfigBuilder, seconds: u64) ConfigBuilder {
        var next = self;
        next._timeout_sec = seconds;
        return next;
    }

    pub fn build(self: ConfigBuilder) !AppConfig {
        const h = self._host orelse return error.MissingHost;
        const k = self._api_key orelse return error.MissingApiKey;
        return .{ .host = h, .api_key = k, .timeout_sec = self._timeout_sec };
    }
};

pub fn main() void {
    const result = (ConfigBuilder{}).timeout(10).build();
    if (result) |cfg| {
        std.debug.print("Config: {s}\n", .{cfg.host});
    } else |err| {
        std.debug.print("[BAD] Caught runtime failure: {s}\n", .{@errorName(err)});
    }
}
