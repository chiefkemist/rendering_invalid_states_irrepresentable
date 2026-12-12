// Stage 1A (GOOD): Nominal Newtype structs separate UserId and OrderId at compile time.

#[derive(Debug)]
struct UserId(String);

#[derive(Debug)]
struct OrderId(String);

impl UserId {
    fn parse(raw: &str) -> Result<Self, &'static str> {
        if raw.starts_with("user_") {
            Ok(Self(raw.to_string()))
        } else {
            Err("UserId must start with 'user_'")
        }
    }
}

impl OrderId {
    fn parse(raw: &str) -> Result<Self, &'static str> {
        if raw.starts_with("ord_") {
            Ok(Self(raw.to_string()))
        } else {
            Err("OrderId must start with 'ord_'")
        }
    }
}

fn get_user(id: &UserId) -> String {
    println!("[GOOD] Fetching user by UserId: {}", id.0);
    "Ada Lovelace".to_string()
}

fn main() {
    let user_id = UserId::parse("user_321").expect("valid user id");
    let order_id = OrderId::parse("ord_123").expect("valid order id");

    let name = get_user(&user_id);
    println!("Loaded: {name} | Separate order: {}", order_id.0);
}
