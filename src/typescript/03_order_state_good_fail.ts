// Stage 2A (IMPOSSIBLE TO COMPILE): Illegal transitions don't even exist on the type.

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

const draft = new DraftOrder("ord_123");

// Compile Error 1: Cannot ship an unpaid draft
draft.ship("TRK-777");

// Compile Error 2: Cannot cancel an already-shipped order
const shipped = draft.pay(4900).ship("TRK-777");
shipped.cancel("Too late!");

// Compile Error 3: Cannot ship a cancelled order
const cancelled = new DraftOrder("ord_456").cancel("Duplicate");
cancelled.ship("TRK-888");
