# Stage 1A (GOOD): Distinct nominal structs + comptime prefix validation.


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
    print("[GOOD] Fetching user by UserId:", id.value)
    return "Ada Lovelace"


def main():
    var user_id = UserId.literal["user_321"]()
    var order_id = OrderId.literal["ord_123"]()

    var name = get_user(user_id)
    print("Loaded:", name, "| Separate order:", order_id.value)
