// Stage 2A (IMPOSSIBLE TO COMPILE): Illegal transitions do not exist on the type.

const DraftOrder = struct {
    id: []const u8,

    pub fn pay(self: DraftOrder, amount_cents: u64) PaidOrder {
        return .{ .id = self.id, .amount_cents = amount_cents };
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
};

const ShippedOrder = struct {
    id: []const u8,
    amount_cents: u64,
    tracking_code: []const u8,
};

pub fn main() void {
    const shipped = (DraftOrder{ .id = "ord_123" }).pay(4900).ship("TRK-777");

    // Compile Error: no field or member function named 'cancel' in 'ShippedOrder'
    _ = shipped.cancel("Too late!");
}
