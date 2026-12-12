// Stage 2A (IMPOSSIBLE TO COMPILE): Illegal transitions AND stale-state reuse fail!

struct DraftOrder {
    id: String,
}
struct PaidOrder {
    id: String,
    amount_cents: u64,
}
struct ShippedOrder {
    id: String,
    amount_cents: u64,
    tracking_code: String,
}
struct CancelledOrder {
    id: String,
    reason: String,
}

impl DraftOrder {
    fn new(id: &str) -> Self {
        Self { id: id.to_string() }
    }
    fn pay(self, amount_cents: u64) -> PaidOrder {
        PaidOrder { id: self.id, amount_cents }
    }
}

impl PaidOrder {
    fn ship(self, tracking_code: &str) -> ShippedOrder {
        ShippedOrder {
            id: self.id,
            amount_cents: self.amount_cents,
            tracking_code: tracking_code.to_string(),
        }
    }
    fn cancel(self, reason: &str) -> CancelledOrder {
        CancelledOrder { id: self.id, reason: reason.to_string() }
    }
}

fn main() {
    let paid = DraftOrder::new("ord_123").pay(4900);
    let shipped = paid.ship("TRK-777");

    // Compile Error E0599: no method named `cancel` found for struct `ShippedOrder`
    let _ = shipped.cancel("Too late!");

    // Compile Error E0382: use of moved value `paid`
    let _ = paid.cancel("Sneaky second transition!");
}
