# Stage 2A (GOOD): Move-only Typestate Order lifecycle.
# Transitions consume 'self' ('deinit self'), so stale states CANNOT be reused,
# and ShippedOrder literally has no '.cancel()' method!


@fieldwise_init
struct DraftOrder(Movable, Writable):
    var id: String

    def pay(deinit self, amount_cents: Int) -> PaidOrder:
        return PaidOrder(self.id^, amount_cents)

    def cancel(deinit self, reason: String) -> CancelledOrder:
        return CancelledOrder(self.id^, reason)


@fieldwise_init
struct PaidOrder(Movable, Writable):
    var id: String
    var amount_cents: Int

    def ship(deinit self, tracking_code: String) -> ShippedOrder:
        return ShippedOrder(self.id^, self.amount_cents, tracking_code)

    def cancel(deinit self, reason: String) -> CancelledOrder:
        return CancelledOrder(self.id^, reason)


@fieldwise_init
struct ShippedOrder(Movable, Writable):
    var id: String
    var amount_cents: Int
    var tracking_code: String


@fieldwise_init
struct CancelledOrder(Movable, Writable):
    var id: String
    var reason: String


def main():
    var shipped = DraftOrder("ord_123").pay(4900).ship("TRK-777")
    var cancelled = DraftOrder("ord_456").pay(1900).cancel("Out of stock")

    print("[GOOD] Shipped:", shipped.id, shipped.amount_cents, shipped.tracking_code)
    print("[GOOD] Cancelled:", cancelled.id, cancelled.reason)
