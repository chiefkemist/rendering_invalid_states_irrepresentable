// Stage 1A (IMPOSSIBLE TO COMPILE): Passing OrderId to get_user(&UserId) fails!

struct UserId(String);
struct OrderId(String);

fn get_user(id: &UserId) -> &str {
    &id.0
}

fn main() {
    let order_id = OrderId("ord_123".to_string());

    // Compile Error E0308: expected `&UserId`, found `&OrderId`
    println!("{}", get_user(&order_id));
}
