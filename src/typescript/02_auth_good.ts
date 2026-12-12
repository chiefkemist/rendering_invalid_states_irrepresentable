// Stage 1B (GOOD): Discriminated union makes "authenticated without token"
// structurally impossible to represent.

type Session =
  | { readonly kind: "anonymous" }
  | {
      readonly kind: "authenticated";
      readonly userId: string;
      readonly sessionToken: string;
    };

function assertNever(value: never): never {
  throw new Error(`Unhandled session variant: ${JSON.stringify(value)}`);
}

function callProtectedApi(session: Session): void {
  switch (session.kind) {
    case "anonymous":
      console.log("[GOOD] Rejected anonymous user");
      return;
    case "authenticated":
      // TypeScript guarantees userId and sessionToken exist here
      console.log(
        `[GOOD] Authorized ${session.userId} with Bearer ${session.sessionToken}`
      );
      return;
    default:
      assertNever(session);
  }
}

callProtectedApi({ kind: "anonymous" });
callProtectedApi({
  kind: "authenticated",
  userId: "user_321",
  sessionToken: "tok_9f8a7c",
});
