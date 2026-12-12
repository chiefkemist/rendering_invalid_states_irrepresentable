// Stage 1B (IMPOSSIBLE TO COMPILE): Cannot represent authenticated without token.

type Session =
  | { readonly kind: "anonymous" }
  | {
      readonly kind: "authenticated";
      readonly userId: string;
      readonly sessionToken: string;
    };

// Compile Error 1: Property 'sessionToken' is missing
const brokenSession: Session = {
  kind: "authenticated",
  userId: "user_321",
};

// Compile Error 2: Cannot read sessionToken without narrowing `kind`
function leakToken(session: Session): string {
  return session.sessionToken;
}

console.log(brokenSession, leakToken({ kind: "anonymous" }));
