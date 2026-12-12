# Stage 1A (BAD): Primitive obsession — UserId and OrderId are both 'String'.
# Compiles cleanly even when we pass an OrderId to get_user()!


def get_user(id: String) -> String:
    print("[BAD] Fetching user by ID:", id)
    return "Ada Lovelace"


def main():
    var user_id = String("user_321")
    var order_id = String("ord_123")

    _ = get_user(user_id)
    _ = get_user(order_id)  # BUG: compiles and runs with an OrderId!
