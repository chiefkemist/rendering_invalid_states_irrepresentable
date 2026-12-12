# Stage 2B (BAD): Classic Builder — allows half-initialized config to compile
# and raise an error at runtime.


@fieldwise_init
struct AppConfig(Copyable, Movable, Writable):
    var host: String
    var api_key: String
    var timeout_sec: Int


struct ConfigBuilder(Movable):
    var _host: Optional[String]
    var _api_key: Optional[String]
    var _timeout_sec: Int

    def __init__(out self):
        self._host = None
        self._api_key = None
        self._timeout_sec = 30

    def timeout(deinit self, seconds: Int) -> Self:
        self._timeout_sec = seconds
        return self^

    def build(deinit self) raises -> AppConfig:
        if not self._host:
            raise Error("Runtime crash! Half-initialized config: missing host")
        if not self._api_key:
            raise Error("Runtime crash! Half-initialized config: missing api_key")
        return AppConfig(
            self._host.take(), self._api_key.take(), self._timeout_sec
        )


def main():
    try:
        # Compiles cleanly, blows up at runtime!
        var cfg = ConfigBuilder().timeout(10).build()
        print(cfg.host)
    except err:
        print("[BAD] Caught runtime failure:", err)
