// Stage 3 (GOOD): Declarative `macro_rules! state_machine!` DSL + `const` config validation.
// Declare the graph ONCE — the macro generates zero-cost typestates & consuming transitions!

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
        $(
            #[derive(Debug)]
            struct $state;
        )+

        #[derive(Debug)]
        struct $machine<S> {
            id: String,
            audit_trail: Vec<String>,
            _state: PhantomData<S>,
        }

        impl $machine<$init> {
            fn new(id: &str) -> Self {
                Self {
                    id: id.to_string(),
                    audit_trail: vec![stringify!($init).to_string()],
                    _state: PhantomData,
                }
            }
        }

        $(
            impl $machine<$from> {
                fn $event(mut self, $arg: $arg_ty) -> $machine<$to> {
                    self.audit_trail.push(format!(
                        "{}({:?})",
                        stringify!($to),
                        $arg
                    ));
                    $machine {
                        id: self.id,
                        audit_trail: self.audit_trail,
                        _state: PhantomData,
                    }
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

const _: () = validate_endpoint("https://hooks.ubuntuhive.tech", 8443, "sk_live_ubuntu_2026");

fn main() {
    let shipped = Order::new("ord_123").pay(4900).ship("TRK-777");
    let cancelled_draft = Order::new("ord_456").cancel("Duplicate");
    let cancelled_paid = Order::new("ord_789").pay(1900).cancel("Out of stock");

    println!("[GOOD MACRO DSL] Shipped: {} | {:?}", shipped.id, shipped.audit_trail);
    println!("[GOOD MACRO DSL] Cancelled Draft: {} | {:?}", cancelled_draft.id, cancelled_draft.audit_trail);
    println!("[GOOD MACRO DSL] Cancelled Paid: {} | {:?}", cancelled_paid.id, cancelled_paid.audit_trail);
}
