# Stage 1B (IMPOSSIBLE TO COMPILE): Cannot construct Authenticated without a token.

from std.utils import Variant


@fieldwise_init
struct Anonymous(Copyable, Movable, Writable):
    pass


@fieldwise_init
struct Authenticated(Copyable, Movable, Writable):
    var user_id: String
    var session_token: String


comptime Session = Variant[Anonymous, Authenticated]


def main():
    # Compile Error: missing required argument 'session_token'
    var broken = Session(Authenticated("user_321"))
    print(broken[Authenticated].user_id)
