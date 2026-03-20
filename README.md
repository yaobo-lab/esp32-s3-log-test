# esp32-s3-log-test

一个基于 Rust 的 ESP32-S3 日志输出示例工程，用来演示不同日志通道下的打印效果与基本配置。

当前工程已经覆盖了以下几种输出方式：

- `RTT`
- `JTAG Serial`
- `UART`
- `log` + `esp-println`
- `defmt`

默认启用的 feature 是 `rtt`。

## 项目目标

这个仓库适合用来做两件事：

- 快速验证 ESP32-S3 在 Rust 环境下的日志输出链路是否正常
- 作为后续项目的最小日志模板，按需切换不同输出方式

## 项目结构

- `src/main.rs`：示例入口，包含不同 feature 下的日志初始化与打印逻辑
- `Cargo.toml`：依赖与 feature 开关定义
- `Embed.toml`：`probe-rs` 配置，当前默认走 `JTAG`，并开启 `RTT`
- `release.sh`：一些常用构建、烧录、连接命令示例
- `rust-toolchain.toml`：指定使用 `esp` Rust toolchain

## 环境要求

建议先准备好以下工具：

- Rust `esp` toolchain
- `cargo` / `cargo build`
- `probe-rs`
- `espflash`
- 可用的 ESP32-S3 开发板
- 对应连接方式的硬件环境

如果你要使用不同日志方式，还需要注意：

- `RTT`：需要调试探针，并通过 `probe-rs`/`cargo embed` 等方式读取 RTT 输出
- `JTAG Serial`：需要目标板支持对应 JTAG 串口输出链路
- `UART`：需要串口连接和串口监视工具
- `defmt`：主机侧需要使用支持 `defmt` 解码的工具链

## Feature 说明

工程通过 Cargo feature 切换不同日志后端：

- `rtt`：使用 `rtt-log` + `log`
- `log`：使用 `esp-println` 的 logger，输出 `log` 宏日志
- `defmt`：使用 `defmt` + `defmt-rtt`
- `jtag`：使用 `esp-println` 的 JTAG serial 输出
- `uart`：使用 `esp-println` 的 UART 输出

默认配置：

```toml
[features]
default = ["rtt"]
```

## 常用命令

### 1. 默认方式构建

默认会启用 `rtt`：

```bash
cargo build
```

### 2. 使用 RTT

```bash
cargo build
probe-rs attach --chip esp32s3 target/xtensa-esp32s3-none-elf/debug/app
```

如果使用 `cargo embed`，可以直接利用仓库中的 `Embed.toml` 读取 RTT 输出。

### 3. 使用 `log` logger

```bash
cargo build --no-default-features --features log
```

这个模式下会初始化：

```rust
esp_println::logger::init_logger(log::LevelFilter::Info);
```

### 4. 使用 JTAG Serial

```bash
cargo build --no-default-features --features jtag
```

### 5. 使用 UART

```bash
cargo build --no-default-features --features uart
```

### 6. 使用 defmt

```bash
cargo build --no-default-features --features defmt
```

## 示例行为

`src/main.rs` 中的示例会：

- 初始化芯片与系统定时器
- 根据 feature 初始化不同日志后端
- 打印 `error / warn / info / debug / trace`
- 每隔 2 秒循环输出一次日志
- 在计数达到一定次数后触发 panic，用于验证异常日志输出

这意味着它不仅能验证普通日志，也能帮助你检查 panic 信息是否能被当前通道正确捕获。

## Embed.toml 当前配置

仓库内的 `Embed.toml` 已配置：

- 芯片型号：`esp32s3`
- 探针协议：`Jtag`
- RTT：已启用
- RTT 上行通道：`channel = 0`

如果你主要验证 RTT，这份配置可以直接复用；如果你改为 UART 或其他方式，可以按自己的硬件环境调整。

## 适合继续扩展的方向

你可以在这个示例基础上继续增加：

- 更细粒度的日志级别控制
- 不同 feature 下的统一日志封装
- 串口波特率与输出目标配置
- 更规范的 panic 输出
- 与 `embassy` 或其他任务框架结合的日志示例

## License

MIT
