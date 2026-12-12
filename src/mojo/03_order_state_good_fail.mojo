# Stage 2A (IMPOSSIBLE TO COMPILE): Illegal transitions AND stale-state reuse fail!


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
    var paid = DraftOrder("ord_123").pay(4900)
    var shipped = paid^.ship("TRK-777")

    # Compile Error 1: ShippedOrder has no '.cancel()' method
    _ = shipped^.cancel("Too late!")

    # Compile Error 2: Even reusing 'paid' is illegal — ownership moved on '.ship()'!
    _ = paid^.cancel("Sneaky second transition!")
