// Stage 1B (BAD): Loose boolean + Option fields allow an impossible state:
// a user marked `authenticated` with NO session token!

struct Session {
    is_authenticated: bool,
    user_id: Option<String>,
    session_token: Option<String>,
}

fn call_protected_api(session: &Session) {
    if !session.is_authenticated {
        println!("[BAD] Rejected anonymous user");
        return;
    }
    let uid = session.user_id.as_deref().unwrap_or("MISSING_USER");
    let tok = session.session_token.as_deref().unwrap_or("MISSING_TOKEN");
    println!("[BAD] Authorized {uid} with header: Bearer {tok}");
}

fn main() {
    // Impossible state compiles with zero warnings:
    let broken = Session {
        is_authenticated: true,
        user_id: None,
        session_token: None,
    };
    call_protected_api(&broken);
}
