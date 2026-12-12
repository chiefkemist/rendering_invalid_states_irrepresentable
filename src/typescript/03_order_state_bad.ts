// Stage 2A (BAD): Mutable OOP state / flag-bag Order.
// Nothing stops an order from being shipped BEFORE payment,
// or being BOTH "shipped" AND "cancelled" at the same time!

class Order {
  status: "draft" | "paid" | "shipped" | "cancelled" = "draft";
  isPaid = false;
  isShipped = false;
  isCancelled = false;
  trackingCode?: string;
  cancelReason?: string;

  constructor(public readonly id: string) {}

  pay() {
    this.isPaid = true;
    this.status = "paid";
  }

  ship(tracking: string) {
    // Forgot to guard against draft or cancelled!
    this.isShipped = true;
    this.trackingCode = tracking;
    this.status = "shipped";
  }

  cancel(reason: string) {
    // Forgot to guard against already shipped!
    this.isCancelled = true;
    this.cancelReason = reason;
    this.status = "cancelled";
  }
}

const order = new Order("ord_123");
order.ship("TRK-777"); // Shipped an unpaid draft!
order.cancel("Customer changed mind"); // Cancelled an already-shipped order!

console.log("[BAD] Order state:", {
  id: order.id,
  isPaid: order.isPaid,
  isShipped: order.isShipped,
  isCancelled: order.isCancelled,
  trackingCode: order.trackingCode,
  cancelReason: order.cancelReason,
});
