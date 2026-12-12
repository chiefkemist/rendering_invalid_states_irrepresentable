// Stage 2B (GOOD): TypeState Builder Pattern.
// Generic boolean flags track required fields; .build() only exists once both are set.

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

// Order of required setters doesn't matter — both compile & run cleanly!
const cfg1 = ConfigBuilder.create()
  .host("https://api.ubuntuhive.tech")
  .apiKey("sk_live_abc123")
  .timeout(15)
  .build();

const cfg2 = ConfigBuilder.create()
  .apiKey("sk_live_xyz789")
  .host("https://edge.ubuntuhive.tech")
  .build();

console.log("[GOOD] cfg1:", cfg1);
console.log("[GOOD] cfg2:", cfg2);
