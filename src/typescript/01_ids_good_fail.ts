// Stage 1A (IMPOSSIBLE TO COMPILE): Compiler rejects ID mix-ups & bad prefixes.

type Brand<T, Name extends string> = T & { readonly __brand: Name };

type UserId = Brand<`user_${string}`, "UserId">;
type OrderId = Brand<`ord_${string}`, "OrderId">;

const makeUserId = (id: `user_${string}`): UserId => id as UserId;
const makeOrderId = (id: `ord_${string}`): OrderId => id as OrderId;

function getUser(id: UserId) {
  return { id, name: "Ada Lovelace" };
}

const orderId = makeOrderId("ord_123");

// Compile Error 1: OrderId is not assignable to UserId
getUser(orderId);

// Compile Error 2: Wrong prefix cannot even construct a UserId
const forgedUser = makeUserId("ord_999");
console.log(forgedUser);
