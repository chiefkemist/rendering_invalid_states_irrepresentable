// Stage 3 (GOOD): Type-level Compile-Time State Machine DSL + Domain Literal Constraints.
// One declarative transition graph drives every valid edge AND validates terminal invariants.

const ORDER_DSL = {
  Draft: ["Paid", "Cancelled"],
  Paid: ["Shipped", "Cancelled"],
  Shipped: [],
  Cancelled: [],
} as const;

type OrderGraph = typeof ORDER_DSL;
type OrderState = keyof OrderGraph;
type AllowedNext<S extends OrderState> = OrderGraph[S][number];

// Compile-time graph invariant: terminal states MUST have zero outgoing edges
type AssertTerminal<G extends Record<string, readonly string[]>, S extends keyof G> =
  G[S] extends readonly [] ? true : never;

const _shippedIsTerminal: AssertTerminal<OrderGraph, "Shipped"> = true;
const _cancelledIsTerminal: AssertTerminal<OrderGraph, "Cancelled"> = true;

// Template-literal domain constraints (zero runtime cost)
type HttpsUrl = `https://${string}`;
type ApiKey = `sk_live_${string}`;
type TrackingCode = `TRK-${number}`;

type TransitionPayload = {
  Paid: { readonly amountCents: number };
  Shipped: { readonly tracking: TrackingCode; readonly webhook: HttpsUrl };
  Cancelled: { readonly reason: string };
  Draft: never;
};

class OrderMachine<S extends OrderState> {
  private constructor(
    public readonly id: string,
    public readonly state: S,
    public readonly history: readonly string[]
  ) {}

  static draft(id: `ord_${number}`): OrderMachine<"Draft"> {
    return new OrderMachine(id, "Draft", ["Draft"]);
  }

  transition<Next extends AllowedNext<S>>(
    next: Next,
    payload: TransitionPayload[Next]
  ): OrderMachine<Next> {
    return new OrderMachine(this.id, next, [
      ...this.history,
      `${next}(${JSON.stringify(payload)})`,
    ]);
  }
}

const apiKey: ApiKey = "sk_live_ubuntu_2026";
const shipped = OrderMachine.draft("ord_123")
  .transition("Paid", { amountCents: 4900 })
  .transition("Shipped", {
    tracking: "TRK-777",
    webhook: "https://hooks.ubuntuhive.tech/orders",
  });

console.log("[GOOD DSL] Shipped:", shipped.id, shipped.state, shipped.history, {
  apiKey,
  _shippedIsTerminal,
  _cancelledIsTerminal,
});
