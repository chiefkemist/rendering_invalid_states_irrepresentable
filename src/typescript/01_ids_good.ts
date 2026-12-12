// Stage 1A (GOOD): Branded types + template-literal smart constructors.
// Nominal identity AND prefix format are enforced at compile time.

type Brand<T, Name extends string> = T & { readonly __brand: Name };

type UserId = Brand<`user_${string}`, "UserId">;
type OrderId = Brand<`ord_${string}`, "OrderId">;

const makeUserId = (id: `user_${string}`): UserId => id as UserId;
const makeOrderId = (id: `ord_${string}`): OrderId => id as OrderId;

type User = {
  readonly id: UserId;
  readonly name: string;
};

function getUser(id: UserId): User {
  console.log(`[GOOD] Fetching user by UserId: ${id}`);
  return { id, name: "Ada Lovelace" };
}

const userId = makeUserId("user_321");
const orderId = makeOrderId("ord_123");

const user = getUser(userId);
console.log("Loaded:", user, "| Separate order:", orderId);
