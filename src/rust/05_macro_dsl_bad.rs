// Stage 3 (BAD): Stringly-typed transition engine + unvalidated config literals.

fn transition<'a>(_current: &str, next: &'a str) -> &'a str {
    next
}

fn main() {
    let state = transition("Shipped", "Cancelled");
    let endpoint = "http://prod.internal:80";
    let api_key = "plain_bad_key";
    println!("[BAD] Corrupted state: {state} | endpoint: {endpoint} | key: {api_key}");
}
