# Stage 3 (IMPOSSIBLE TO COMPILE): Mojo comptime DSL rejects illegal transitions
# AND malformed endpoint configs before runtime!

comptime DRAFT = 0
comptime PAID = 1
comptime SHIPPED = 2
comptime CANCELLED = 3


def can_transition(from_state: Int, to_state: Int) -> Bool:
    if from_state == DRAFT:
        return to_state == PAID or to_state == CANCELLED
    if from_state == PAID:
        return to_state == SHIPPED or to_state == CANCELLED
    return False


struct OrderMachine[state: Int](Movable):
    var id: String

    def __init__(out self, var id: String):
        self.id = id^

    @staticmethod
    def draft[raw_id: StaticString]() -> OrderMachine[DRAFT]:
        comptime assert raw_id.startswith("ord_"), "Order ID must start with 'ord_'"
        return OrderMachine[DRAFT](String(raw_id))

    def transition[next_state: Int](deinit self) -> OrderMachine[next_state]:
        comptime assert can_transition(
            Self.state, next_state
        ), "Illegal order transition rejected at compile time!"
        return OrderMachine[next_state](self.id^)


def validated_endpoint[
    url: StaticString, port: Int, api_key: StaticString
]() -> String:
    comptime assert url.startswith("https://"), "Endpoint URL must use https://"
    comptime assert (
        port >= 1024 and port <= 65535
    ), "Port must be an unprivileged port (1024..65535)"
    comptime assert api_key.startswith(
        "sk_live_"
    ), "API key must start with 'sk_live_'"
    return String(url) + ":" + String(port)


def main():
    var shipped = (
        OrderMachine[DRAFT]
        .draft["ord_123"]()
        .transition[PAID]()
        .transition[SHIPPED]()
    )

    # Compile Error 1: Illegal transition SHIPPED -> CANCELLED caught at comptime!
    _ = shipped^.transition[CANCELLED]()

    # Compile Error 2: Non-HTTPS endpoint & privileged port caught at comptime!
    _ = validated_endpoint["http://insecure.local", 80, "bad_key"]()
