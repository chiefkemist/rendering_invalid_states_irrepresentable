// Stage 3 (IMPOSSIBLE TO COMPILE): The compile-time DSL rejects illegal transitions,
// malformed domain literals, AND broken graph definitions!

const ORDER_DSL = {
  Draft: ["Paid", "Cancelled"],
  Paid: ["Shipped", "Cancelled"],
  Shipped: [],
  Cancelled: [],
} as const;

type OrderGraph = typeof ORDER_DSL;
type OrderState = keyof OrderGraph;
type AllowedNext<S extends OrderState> = OrderGraph[S][number];

type AssertTerminal<G extends Record<string, readonly string[]>, S extends keyof G> =
  G[S] extends readonly [] ? true : never;

type HttpsUrl = `https://${string}`;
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
    public readonly state: S
  ) {}

  static draft(id: `ord_${number}`): OrderMachine<"Draft"> {
    return new OrderMachine(id, "Draft");
  }

  transition<Next extends AllowedNext<S>>(
    next: Next,
    payload: TransitionPayload[Next]
  ): OrderMachine<Next> {
    return new OrderMachine(this.id, next);
  }
}

const shipped = OrderMachine.draft("ord_123")
  .transition("Paid", { amountCents: 4900 })
  .transition("Shipped", {
    tracking: "TRK-777",
    webhook: "https://hooks.ubuntuhive.tech/orders",
  });

// Compile Error 1: "Cancelled" is not assignable to AllowedNext<"Shipped"> (never)
shipped.transition("Cancelled", { reason: "Too late" });

// Compile Error 2: Malformed domain literals rejected at compile time
OrderMachine.draft("ord_999")
  .transition("Paid", { amountCents: 100 })
  .transition("Shipped", {
    tracking: "INVALID-CODE",
    webhook: "http://insecure.local",
  });

// Compile Error 3: Graph invariant rejects a broken DSL where Shipped isn't terminal
const BROKEN_DSL = {
  Draft: ["Paid"],
  Paid: ["Shipped"],
  Shipped: ["Cancelled"],
  Cancelled: [],
} as const;
const _mustFail: AssertTerminal<typeof BROKEN_DSL, "Shipped"> = true;
console.log(_mustFail);
