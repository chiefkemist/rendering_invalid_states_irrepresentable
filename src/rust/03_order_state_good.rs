#![allow(dead_code)]
// Stage 2A (GOOD): Encoding States as Types (Typestate Pattern).
// Consuming `self` moves ownership: once transitioned, the old state is gone!

#[derive(Debug)]
struct DraftOrder {
    id: String,
}

#[derive(Debug)]
struct PaidOrder {
    id: String,
    amount_cents: u64,
}

#[derive(Debug)]
struct ShippedOrder {
    id: String,
    amount_cents: u64,
    tracking_code: String,
}

#[derive(Debug)]
struct CancelledOrder {
    id: String,
    reason: String,
}

impl DraftOrder {
    fn new(id: &str) -> Self {
        Self { id: id.to_string() }
    }

    fn pay(self, amount_cents: u64) -> PaidOrder {
        PaidOrder {
            id: self.id,
            amount_cents,
        }
    }

    fn cancel(self, reason: &str) -> CancelledOrder {
        CancelledOrder {
            id: self.id,
            reason: reason.to_string(),
        }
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
        CancelledOrder {
            id: self.id,
            reason: reason.to_string(),
        }
    }
}

fn main() {
    let shipped = DraftOrder::new("ord_123").pay(4900).ship("TRK-777");
    let cancelled = DraftOrder::new("ord_456").pay(1900).cancel("Out of stock");

    println!("[GOOD] Shipped: {:?}", shipped);
    println!("[GOOD] Cancelled: {:?}", cancelled);
}
