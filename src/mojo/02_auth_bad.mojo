# Stage 1B (BAD): Loose boolean + Optional fields allow an impossible state:
# a user marked 'authenticated' with NO session token!


@fieldwise_init
struct Session(Copyable, Movable):
    var is_authenticated: Bool
    var user_id: Optional[String]
    var session_token: Optional[String]


def call_protected_api(session: Session):
    if not session.is_authenticated:
        print("[BAD] Rejected anonymous user")
        return

    var uid = session.user_id.or_else("MISSING_USER")
    var tok = session.session_token.or_else("MISSING_TOKEN")
    print("[BAD] Authorized", uid, "with header: Bearer", tok)


def main():
    # Impossible state compiles with zero errors:
    var broken = Session(True, None, None)
    call_protected_api(broken)
