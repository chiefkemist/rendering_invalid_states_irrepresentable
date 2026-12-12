// Stage 2A (BAD): Mutable flag-bag Order.
// Compiles cleanly even when an order is shipped unpaid AND also cancelled!

const std = @import("std");

const Order = struct {
    id: []const u8,
    is_paid: bool = false,
    is_shipped: bool = false,
    is_cancelled: bool = false,
    tracking_code: ?[]const u8 = null,
    cancel_reason: ?[]const u8 = null,

    pub fn ship(self: *Order, tracking: []const u8) void {
        self.is_shipped = true;
        self.tracking_code = tracking;
    }

    pub fn cancel(self: *Order, reason: []const u8) void {
        self.is_cancelled = true;
        self.cancel_reason = reason;
    }
};

pub fn main() void {
    var order = Order{ .id = "ord_123" };
    order.ship("TRK-777");
    order.cancel("Customer changed mind");

    std.debug.print(
        "[BAD] Order {s} | is_paid={} | is_shipped={} ({?s}) | is_cancelled={} ({?s})\n",
        .{
            order.id,
            order.is_paid,
            order.is_shipped,
            order.tracking_code,
            order.is_cancelled,
            order.cancel_reason,
        },
    );
}
