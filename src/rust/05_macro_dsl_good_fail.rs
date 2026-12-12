// Stage 3 (IMPOSSIBLE TO COMPILE): Macro DSL never generates illegal transitions,
// AND `const` validation rejects bad endpoints at compile time!

use std::marker::PhantomData;

macro_rules! state_machine {
    (
        $machine:ident {
            initial: $init:ident;
            states: [ $( $state:ident ),+ $(,)? ];
            transitions: [
                $( $from:ident -- $event:ident ( $arg:ident : $arg_ty:ty ) --> $to:ident ),+ $(,)?
            ];
        }
    ) => {
        $( struct $state; )+

        struct $machine<S> {
            id: String,
            _state: PhantomData<S>,
        }

        impl $machine<$init> {
            fn new(id: &str) -> Self {
                Self { id: id.to_string(), _state: PhantomData }
            }
        }

        $(
            impl $machine<$from> {
                fn $event(self, _arg: $arg_ty) -> $machine<$to> {
                    $machine { id: self.id, _state: PhantomData }
                }
            }
        )+
    };
}

state_machine! {
    Order {
        initial: Draft;
        states: [Draft, Paid, Shipped, Cancelled];
        transitions: [
            Draft -- pay(amount_cents: u64) --> Paid,
            Draft -- cancel(reason: &str)   --> Cancelled,
            Paid  -- ship(tracking: &str)   --> Shipped,
            Paid  -- cancel(reason: &str)   --> Cancelled,
        ];
    }
}

const fn starts_with(s: &str, prefix: &str) -> bool {
    let sb = s.as_bytes();
    let pb = prefix.as_bytes();
    if sb.len() < pb.len() {
        return false;
    }
    let mut i = 0;
    while i < pb.len() {
        if sb[i] != pb[i] {
            return false;
        }
        i += 1;
    }
    true
}

const fn validate_endpoint(url: &str, port: u16, api_key: &str) {
    assert!(starts_with(url, "https://"), "Endpoint URL must use https://");
    assert!(port >= 1024, "Port must be an unprivileged port (>= 1024)");
    assert!(starts_with(api_key, "sk_live_"), "API key must start with 'sk_live_'");
}

// Compile Error 1 (E0080): Compile-time const panic on insecure endpoint!
const _: () = validate_endpoint("http://insecure.local", 80, "bad_key");

fn main() {
    let shipped = Order::new("ord_123").pay(4900).ship("TRK-777");

    // Compile Error 2 (E0599): Macro DSL never generated `.cancel()` on Order<Shipped>!
    let _ = shipped.cancel("Too late!");
}
