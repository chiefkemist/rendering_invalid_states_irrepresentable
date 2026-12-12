// Stage 2A (GOOD): Encoding States as distinct Zig structs (Typestate Pattern).
// ShippedOrder has NO `.cancel()`; CancelledOrder has NO `.ship()`!

const std = @import("std");

const DraftOrder = struct {
    id: []const u8,

    pub fn pay(self: DraftOrder, amount_cents: u64) PaidOrder {
        return .{ .id = self.id, .amount_cents = amount_cents };
    }

    pub fn cancel(self: DraftOrder, reason: []const u8) CancelledOrder {
        return .{ .id = self.id, .reason = reason };
    }
};

const PaidOrder = struct {
    id: []const u8,
    amount_cents: u64,

    pub fn ship(self: PaidOrder, tracking_code: []const u8) ShippedOrder {
        return .{
            .id = self.id,
            .amount_cents = self.amount_cents,
            .tracking_code = tracking_code,
        };
    }

    pub fn cancel(self: PaidOrder, reason: []const u8) CancelledOrder {
        return .{ .id = self.id, .reason = reason };
    }
};

const ShippedOrder = struct {
    id: []const u8,
    amount_cents: u64,
    tracking_code: []const u8,
};

const CancelledOrder = struct {
    id: []const u8,
    reason: []const u8,
};

pub fn main() void {
    const shipped = (DraftOrder{ .id = "ord_123" }).pay(4900).ship("TRK-777");
    const cancelled = (DraftOrder{ .id = "ord_456" }).pay(1900).cancel("Out of stock");

    std.debug.print(
        "[GOOD] Shipped: {s} ({d}c, {s})\n",
        .{ shipped.id, shipped.amount_cents, shipped.tracking_code },
    );
    std.debug.print(
        "[GOOD] Cancelled: {s} ({s})\n",
        .{ cancelled.id, cancelled.reason },
    );
}
