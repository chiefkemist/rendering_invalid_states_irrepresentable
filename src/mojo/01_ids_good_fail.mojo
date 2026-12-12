# Stage 1A (IMPOSSIBLE TO COMPILE): Compiler rejects ID mix-ups & bad prefixes.


@fieldwise_init
struct UserId(Copyable, Movable, Writable):
    var value: String

    @staticmethod
    def literal[raw: StaticString]() -> Self:
        comptime assert raw.startswith("user_"), "UserId must start with 'user_'"
        return Self(String(raw))


@fieldwise_init
struct OrderId(Copyable, Movable, Writable):
    var value: String

    @staticmethod
    def literal[raw: StaticString]() -> Self:
        comptime assert raw.startswith("ord_"), "OrderId must start with 'ord_'"
        return Self(String(raw))


def get_user(id: UserId) -> String:
    return id.value


def main():
    var order_id = OrderId.literal["ord_123"]()

    # Compile Error 1: OrderId cannot be passed where UserId is expected
    _ = get_user(order_id)

    # Compile Error 2: Wrong prefix caught at compile time by 'comptime assert'
    var forged = UserId.literal["ord_999"]()
    print(forged.value)
