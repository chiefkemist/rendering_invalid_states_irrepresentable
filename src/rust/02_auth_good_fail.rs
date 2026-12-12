// Stage 1B (IMPOSSIBLE TO COMPILE): Authenticated variant requires session_token.

enum Session {
    Anonymous,
    Authenticated {
        user_id: String,
        session_token: String,
    },
}

fn main() {
    // Compile Error E0063: missing field `session_token`
    let broken = Session::Authenticated {
        user_id: "user_321".to_string(),
    };
    let _ = broken;
}
