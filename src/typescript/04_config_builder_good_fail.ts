// Stage 2B (IMPOSSIBLE TO COMPILE): Half-initialized config rejected at compile time.

type AppConfig = {
  readonly host: string;
  readonly apiKey: string;
  readonly timeoutSec: number;
};

class ConfigBuilder<
  HasHost extends boolean = false,
  HasApiKey extends boolean = false,
> {
  // Phantom marker (zero runtime cost) — prevents structural type erasure
  declare readonly __state: readonly [HasHost, HasApiKey];

  private constructor(
    private readonly _host: string | undefined,
    private readonly _apiKey: string | undefined,
    private readonly _timeoutSec: number
  ) {}

  static create(): ConfigBuilder<false, false> {
    return new ConfigBuilder(undefined, undefined, 30);
  }

  host(host: string): ConfigBuilder<true, HasApiKey> {
    return new ConfigBuilder(host, this._apiKey, this._timeoutSec);
  }

  apiKey(key: string): ConfigBuilder<HasHost, true> {
    return new ConfigBuilder(this._host, key, this._timeoutSec);
  }

  timeout(seconds: number): ConfigBuilder<HasHost, HasApiKey> {
    return new ConfigBuilder(this._host, this._apiKey, seconds);
  }

  build(this: ConfigBuilder<true, true>): AppConfig {
    return {
      host: this._host!,
      apiKey: this._apiKey!,
      timeoutSec: this._timeoutSec,
    };
  }
}

// Compile Error 1: Missing BOTH host and apiKey
const emptyCfg = ConfigBuilder.create().timeout(10).build();

// Compile Error 2: Still missing apiKey
const partialCfg = ConfigBuilder.create()
  .host("https://api.ubuntuhive.tech")
  .build();

console.log(emptyCfg, partialCfg);
