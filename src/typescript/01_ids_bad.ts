// Stage 1A (BAD): Primitive obsession — UserId and OrderId are both `string`.
// Compiles cleanly, even when we pass an OrderId to getUser()!

function getUser(id: string) {
  console.log(`[BAD] Fetching user by ID: ${id}`);
  return { id, name: "Ada Lovelace" };
}

const userId = "user_321";
const orderId = "ord_123";

getUser(userId);
getUser(orderId); // BUG: compiles and runs with an OrderId!
