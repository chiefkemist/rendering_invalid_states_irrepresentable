# Stage 1B (GOOD): Tagged sum type ('Variant') makes "authenticated without token"
# impossible to represent.

from std.utils import Variant


@fieldwise_init
struct Anonymous(Copyable, Movable, Writable):
    pass


@fieldwise_init
struct Authenticated(Copyable, Movable, Writable):
    var user_id: String
    var session_token: String


comptime Session = Variant[Anonymous, Authenticated]


def call_protected_api(session: Session):
    if session.isa[Anonymous]():
        print("[GOOD] Rejected anonymous user")
        return

    ref authed = session[Authenticated]
    print("[GOOD] Authorized", authed.user_id, "with Bearer", authed.session_token)


def main():
    var anon = Session(Anonymous())
    var authed = Session(Authenticated("user_321", "tok_9f8a7c"))

    call_protected_api(anon)
    call_protected_api(authed)
