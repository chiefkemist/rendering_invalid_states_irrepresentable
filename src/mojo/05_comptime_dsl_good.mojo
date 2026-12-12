# Stage 3 (GOOD): Mojo 'comptime' State Machine DSL + Compile-Time Config Validator.
# Zero runtime checks: graph invariants, transitions, URLs, ports, and key prefixes
# are all verified by the compiler before a single instruction executes!

comptime DRAFT = 0
comptime PAID = 1
comptime SHIPPED = 2
comptime CANCELLED = 3
comptime NUM_STATES = 4


def is_terminal(state: Int) -> Bool:
    return state == SHIPPED or state == CANCELLED


def can_transition(from_state: Int, to_state: Int) -> Bool:
    if from_state == DRAFT:
        return to_state == PAID or to_state == CANCELLED
    if from_state == PAID:
        return to_state == SHIPPED or to_state == CANCELLED
    return False


def verify_graph_invariants() -> Bool:
    # Verify at comptime that NO terminal state has any outgoing edge
    for s in range(NUM_STATES):
        if is_terminal(s):
            for t in range(NUM_STATES):
                if can_transition(s, t):
                    return False
    return True


def state_name[state: Int]() -> StaticString:
    comptime if state == DRAFT:
        return "Draft"
    elif state == PAID:
        return "Paid"
    elif state == SHIPPED:
        return "Shipped"
    else:
        return "Cancelled"


struct OrderMachine[state: Int](Movable, Writable):
    var id: String
    var audit_trail: String

    def __init__(out self, var id: String, var audit_trail: String):
        self.id = id^
        self.audit_trail = audit_trail^

    @staticmethod
    def draft[raw_id: StaticString]() -> OrderMachine[DRAFT]:
        comptime assert verify_graph_invariants(), "Broken state machine graph!"
        comptime assert raw_id.startswith("ord_"), "Order ID must start with 'ord_'"
        return OrderMachine[DRAFT](String(raw_id), "Draft")

    def transition[next_state: Int](
        deinit self, note: String
    ) -> OrderMachine[next_state]:
        comptime assert can_transition(
            Self.state, next_state
        ), "Illegal order transition rejected at compile time!"
        var trail = (
            self.audit_trail
            + " -> "
            + String(state_name[next_state]())
            + "("
            + note
            + ")"
        )
        return OrderMachine[next_state](self.id^, trail^)


def validated_endpoint[
    url: StaticString, port: Int, api_key: StaticString
]() -> String:
    comptime assert url.startswith("https://"), "Endpoint URL must use https://"
    comptime assert (
        port >= 1024 and port <= 65535
    ), "Port must be an unprivileged port (1024..65535)"
    comptime assert api_key.startswith(
        "sk_live_"
    ), "API key must start with 'sk_live_'"
    return String(url) + ":" + String(port)


def main():
    var endpoint = validated_endpoint[
        "https://hooks.ubuntuhive.tech", 8443, "sk_live_ubuntu_2026"
    ]()
    var shipped = (
        OrderMachine[DRAFT]
        .draft["ord_123"]()
        .transition[PAID]("$49.00")
        .transition[SHIPPED]("TRK-777")
    )
    print("[GOOD COMPTIME DSL] Order:", shipped.id, "| Trail:", shipped.audit_trail)
    print("[GOOD COMPTIME DSL] Verified endpoint:", endpoint)
