# Stage 2B (GOOD): Parameterized Typestate Builder in Mojo.
# Compile-time Bool parameters track required fields; '.build()' asserts both at comptime!


@fieldwise_init
struct AppConfig(Copyable, Movable, Writable):
    var host: String
    var api_key: String
    var timeout_sec: Int


struct ConfigBuilder[has_host: Bool = False, has_api_key: Bool = False](Movable):
    var _host: String
    var _api_key: String
    var _timeout_sec: Int

    def __init__(out self):
        self._host = ""
        self._api_key = ""
        self._timeout_sec = 30

    def __init__(out self, var host: String, var api_key: String, timeout_sec: Int):
        self._host = host^
        self._api_key = api_key^
        self._timeout_sec = timeout_sec

    def host(deinit self, value: String) -> ConfigBuilder[True, Self.has_api_key]:
        return ConfigBuilder[True, Self.has_api_key](
            value, self._api_key^, self._timeout_sec
        )

    def api_key(deinit self, value: String) -> ConfigBuilder[Self.has_host, True]:
        return ConfigBuilder[Self.has_host, True](
            self._host^, value, self._timeout_sec
        )

    def timeout(
        deinit self, seconds: Int
    ) -> ConfigBuilder[Self.has_host, Self.has_api_key]:
        return ConfigBuilder[Self.has_host, Self.has_api_key](
            self._host^, self._api_key^, seconds
        )

    def build(deinit self) -> AppConfig:
        comptime assert Self.has_host, "Cannot build Config: missing required 'host'"
        comptime assert (
            Self.has_api_key
        ), "Cannot build Config: missing required 'api_key'"
        return AppConfig(self._host^, self._api_key^, self._timeout_sec)


def main():
    var cfg1 = (
        ConfigBuilder()
        .host("https://api.ubuntuhive.tech")
        .api_key("sk_live_abc123")
        .timeout(15)
        .build()
    )
    var cfg2 = (
        ConfigBuilder()
        .api_key("sk_live_xyz789")
        .host("https://edge.ubuntuhive.tech")
        .build()
    )
    print("[GOOD] cfg1:", cfg1.host, cfg1.api_key, cfg1.timeout_sec)
    print("[GOOD] cfg2:", cfg2.host, cfg2.api_key, cfg2.timeout_sec)
