# Stage 2A (BAD): Mutable flag-bag Order.
# Nothing stops shipping an unpaid order OR being BOTH shipped AND cancelled!


struct Order(Copyable, Movable):
    var id: String
    var is_paid: Bool
    var is_shipped: Bool
    var is_cancelled: Bool
    var tracking_code: Optional[String]
    var cancel_reason: Optional[String]

    def __init__(out self, id: String):
        self.id = id
        self.is_paid = False
        self.is_shipped = False
        self.is_cancelled = False
        self.tracking_code = None
        self.cancel_reason = None

    def ship(mut self, tracking: String):
        self.is_shipped = True
        self.tracking_code = tracking

    def cancel(mut self, reason: String):
        self.is_cancelled = True
        self.cancel_reason = reason


def main():
    var order = Order("ord_123")
    order.ship("TRK-777")  # Shipped unpaid draft!
    order.cancel("Customer changed mind")  # Cancelled already-shipped order!

    print(
        "[BAD] Order",
        order.id,
        "| is_paid:",
        order.is_paid,
        "| is_shipped:",
        order.is_shipped,
        "| is_cancelled:",
        order.is_cancelled,
    )
