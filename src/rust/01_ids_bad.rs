// Stage 1A (BAD): Primitive obsession — UserId and OrderId are both `&str`.
// Compiles cleanly even when we pass an OrderId to get_user()!

fn get_user(id: &str) -> String {
    println!("[BAD] Fetching user by ID: {id}");
    "Ada Lovelace".to_string()
}

fn main() {
    let user_id = "user_321";
    let order_id = "ord_123";

    let _ = get_user(user_id);
    let _ = get_user(order_id); // BUG: compiles and runs with an OrderId!
}
