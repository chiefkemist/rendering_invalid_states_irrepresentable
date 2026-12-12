// Stage 1B (BAD): Loose boolean + optional fields allow an impossible state:
// a user marked `authenticated` with NO session token!

type Session = {
  isAuthenticated: boolean;
  userId?: string;
  sessionToken?: string;
};

function callProtectedApi(session: Session) {
  if (!session.isAuthenticated) {
    console.log("[BAD] Rejected anonymous user");
    return;
  }
  // Compiles cleanly even though sessionToken is undefined!
  console.log(
    `[BAD] Authorized ${session.userId} with header: Bearer ${session.sessionToken}`
  );
}

// Impossible state compiles with zero errors:
const brokenSession: Session = { isAuthenticated: true };
callProtectedApi(brokenSession);
