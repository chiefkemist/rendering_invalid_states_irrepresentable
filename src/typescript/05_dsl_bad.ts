// Stage 3 (BAD): Stringly-typed transition engine + unvalidated config literals.
// Even an AI agent hallucinating "Shipped" -> "Cancelled" or an http:// URL compiles cleanly!

type Order = { id: string; state: string };

function transition(order: Order, nextState: string): Order {
  return { ...order, state: nextState };
}

const shipped: Order = { id: "ord_123", state: "Shipped" };
const corrupted = transition(shipped, "Cancelled");
const insecureHost = "http://prod.internal"; // Not HTTPS!
const badTracking = "NOT-A-TRACKING-CODE";

console.log("[BAD] Corrupted order:", corrupted, { insecureHost, badTracking });
