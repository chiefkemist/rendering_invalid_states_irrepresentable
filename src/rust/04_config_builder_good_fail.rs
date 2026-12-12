// Stage 2B (IMPOSSIBLE TO COMPILE): `.build()` does not exist on ConfigBuilder<HasHost, NoApiKey>!

use std::marker::PhantomData;

struct AppConfig {
    host: String,
    api_key: String,
    timeout_sec: u64,
}

struct NoHost;
struct HasHost;
struct NoApiKey;
struct HasApiKey;

struct ConfigBuilder<H, K> {
    host: Option<String>,
    api_key: Option<String>,
    timeout_sec: u64,
    _markers: PhantomData<(H, K)>,
}

impl ConfigBuilder<NoHost, NoApiKey> {
    fn new() -> Self {
        Self {
            host: None,
            api_key: None,
            timeout_sec: 30,
            _markers: PhantomData,
        }
    }
}

impl<H, K> ConfigBuilder<H, K> {
    fn host(self, host: &str) -> ConfigBuilder<HasHost, K> {
        ConfigBuilder {
            host: Some(host.to_string()),
            api_key: self.api_key,
            timeout_sec: self.timeout_sec,
            _markers: PhantomData,
        }
    }

    fn timeout(mut self, seconds: u64) -> Self {
        self.timeout_sec = seconds;
        self
    }
}

impl ConfigBuilder<HasHost, HasApiKey> {
    fn build(self) -> AppConfig {
        AppConfig {
            host: self.host.unwrap(),
            api_key: self.api_key.unwrap(),
            timeout_sec: self.timeout_sec,
        }
    }
}

fn main() {
    // Compile Error E0599: `build` only exists for ConfigBuilder<HasHost, HasApiKey>
    let _partial = ConfigBuilder::new()
        .host("https://api.ubuntuhive.tech")
        .timeout(10)
        .build();
}
