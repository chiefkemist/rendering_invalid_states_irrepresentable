// Stage 2A (BAD): Mutable flag-bag Order.
// Compiles cleanly even when an order is shipped unpaid AND also cancelled!

struct Order {
    id: String,
    is_paid: bool,
    is_shipped: bool,
    is_cancelled: bool,
    tracking_code: Option<String>,
    cancel_reason: Option<String>,
}

impl Order {
    fn new(id: &str) -> Self {
        Self {
            id: id.to_string(),
            is_paid: false,
            is_shipped: false,
            is_cancelled: false,
            tracking_code: None,
            cancel_reason: None,
        }
    }

    fn ship(&mut self, tracking: &str) {
        self.is_shipped = true;
        self.tracking_code = Some(tracking.to_string());
    }

    fn cancel(&mut self, reason: &str) {
        self.is_cancelled = true;
        self.cancel_reason = Some(reason.to_string());
    }
}

fn main() {
    let mut order = Order::new("ord_123");
    order.ship("TRK-777");
    order.cancel("Customer changed mind");

    println!(
        "[BAD] Order {} | is_paid={} | is_shipped={} ({:?}) | is_cancelled={} ({:?})",
        order.id,
        order.is_paid,
        order.is_shipped,
        order.tracking_code,
        order.is_cancelled,
        order.cancel_reason
    );
}
