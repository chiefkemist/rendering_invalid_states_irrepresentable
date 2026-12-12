# Stage 3 (BAD): Runtime string state machine + unvalidated endpoint config.


def transition(state: String, next_state: String) -> String:
    return next_state


def main():
    var state = transition("Shipped", "Cancelled")
    var endpoint = "http://prod.internal:80"  # Insecure HTTP & privileged port!
    var api_key = "plain_bad_key"
    print("[BAD] Corrupted state:", state, "| endpoint:", endpoint, "| key:", api_key)
