// Stage 2B (BAD): Classic fluent Builder — allows a half-initialized config
// to compile and explode at runtime.

type AppConfig = {
  host: string;
  apiKey: string;
  timeoutSec: number;
};

class ConfigBuilder {
  private _host?: string;
  private _apiKey?: string;
  private _timeoutSec = 30;

  host(host: string): this {
    this._host = host;
    return this;
  }

  apiKey(key: string): this {
    this._apiKey = key;
    return this;
  }

  timeout(seconds: number): this {
    this._timeoutSec = seconds;
    return this;
  }

  build(): AppConfig {
    if (!this._host || !this._apiKey) {
      throw new Error(
        `Runtime crash! Half-initialized config: host=${this._host}, apiKey=${this._apiKey}`
      );
    }
    return {
      host: this._host,
      apiKey: this._apiKey,
      timeoutSec: this._timeoutSec,
    };
  }
}

try {
  // Compiles with zero warnings, crashes in production!
  const cfg = new ConfigBuilder().timeout(10).build();
  console.log(cfg);
} catch (err) {
  console.log("[BAD] Caught runtime failure:", (err as Error).message);
}
