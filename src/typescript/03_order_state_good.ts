// Stage 2A (GOOD): Encoding States as Types (Typestate Pattern).
// Valid transitions: Draft -> Paid -> Shipped | Cancelled, and Draft -> Cancelled.
// ShippedOrder has NO .cancel(); CancelledOrder has NO .ship()!

class DraftOrder {
  constructor(public readonly id: string) {}

  pay(amountCents: number): PaidOrder {
    return new PaidOrder(this.id, amountCents);
  }

  cancel(reason: string): CancelledOrder {
    return new CancelledOrder(this.id, reason);
  }
}

class PaidOrder {
  constructor(
    public readonly id: string,
    public readonly amountCents: number
  ) {}

  ship(trackingCode: string): ShippedOrder {
    return new ShippedOrder(this.id, this.amountCents, trackingCode);
  }

  cancel(reason: string): CancelledOrder {
    return new CancelledOrder(this.id, reason);
  }
}

class ShippedOrder {
  constructor(
    public readonly id: string,
    public readonly amountCents: number,
    public readonly trackingCode: string
  ) {}
}

class CancelledOrder {
  constructor(
    public readonly id: string,
    public readonly reason: string
  ) {}
}

const shipped = new DraftOrder("ord_123").pay(4900).ship("TRK-777");
const cancelled = new DraftOrder("ord_456").pay(1900).cancel("Out of stock");

console.log("[GOOD] Shipped:", shipped);
console.log("[GOOD] Cancelled:", cancelled);
