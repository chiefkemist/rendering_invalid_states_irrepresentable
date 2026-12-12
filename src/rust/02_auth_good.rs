// Stage 1B (GOOD): Rust enum (sum type) makes "authenticated without token"
// structurally impossible to represent.

enum Session {
    Anonymous,
    Authenticated {
        user_id: String,
        session_token: String,
    },
}

fn call_protected_api(session: &Session) {
    match session {
        Session::Anonymous => println!("[GOOD] Rejected anonymous user"),
        Session::Authenticated {
            user_id,
            session_token,
        } => println!("[GOOD] Authorized {user_id} with Bearer {session_token}"),
    }
}

fn main() {
    call_protected_api(&Session::Anonymous);
    call_protected_api(&Session::Authenticated {
        user_id: "user_321".to_string(),
        session_token: "tok_9f8a7c".to_string(),
    });
}
