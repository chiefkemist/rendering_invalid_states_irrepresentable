// Stage 2B (GOOD): TypeState Builder Pattern with PhantomData.
// Zero-sized marker types ensure `.build()` only compiles once BOTH host & api_key are set!

use std::marker::PhantomData;

#[allow(dead_code)]
#[derive(Debug)]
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

    fn api_key(self, key: &str) -> ConfigBuilder<H, HasApiKey> {
        ConfigBuilder {
            host: self.host,
            api_key: Some(key.to_string()),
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
            host: self.host.expect("guaranteed by HasHost typestate"),
            api_key: self.api_key.expect("guaranteed by HasApiKey typestate"),
            timeout_sec: self.timeout_sec,
        }
    }
}

fn main() {
    let cfg1 = ConfigBuilder::new()
        .host("https://api.ubuntuhive.tech")
        .api_key("sk_live_abc123")
        .timeout(15)
        .build();

    let cfg2 = ConfigBuilder::new()
        .api_key("sk_live_xyz789")
        .host("https://edge.ubuntuhive.tech")
        .build();

    println!("[GOOD] cfg1: {:?}", cfg1);
    println!("[GOOD] cfg2: {:?}", cfg2);
}
