// Stage 2B (BAD): Classic Builder — compiles cleanly with missing required fields
// and returns an Err at runtime.

#[allow(dead_code)]
#[derive(Debug)]
struct AppConfig {
    host: String,
    api_key: String,
    timeout_sec: u64,
}

struct ConfigBuilder {
    host: Option<String>,
    api_key: Option<String>,
    timeout_sec: u64,
}

impl ConfigBuilder {
    fn new() -> Self {
        Self {
            host: None,
            api_key: None,
            timeout_sec: 30,
        }
    }

    fn timeout(mut self, seconds: u64) -> Self {
        self.timeout_sec = seconds;
        self
    }

    fn build(self) -> Result<AppConfig, String> {
        let host = self
            .host
            .ok_or_else(|| "Runtime crash! Half-initialized config: missing host".to_string())?;
        let api_key = self
            .api_key
            .ok_or_else(|| "Runtime crash! Half-initialized config: missing api_key".to_string())?;
        Ok(AppConfig {
            host,
            api_key,
            timeout_sec: self.timeout_sec,
        })
    }
}

fn main() {
    match ConfigBuilder::new().timeout(10).build() {
        Ok(cfg) => println!("{:?}", cfg),
        Err(err) => println!("[BAD] Caught runtime failure: {err}"),
    }
}
