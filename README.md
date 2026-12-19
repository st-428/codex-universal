# codex-universal

`codex-universal` 是 [OpenAI Codex](http://platform.openai.com/docs/codex) 所提供基礎 Docker 映像的參考實作。

本儲存庫旨在協助開發者自訂 Codex 中的環境，提供一個可於本機拉取並執行的類似映像。這並非完全相同的環境，但有助於除錯與開發。

如需環境設定的更多細節，請參閱 [OpenAI Codex](http://platform.openai.com/docs/codex)。

## 使用方式

Docker 映像可透過以下指令取得：

```
docker pull ghcr.io/openai/codex-universal:latest
```

本儲存庫會為 linux/amd64 與 linux/arm64 建置映像，但我們僅執行 linux/amd64 版本。
您安裝的 Docker 可能透過 `--platform linux/amd64` 旗標支援 linux/amd64 模擬。

arm64 映像與 amd64 映像有以下兩點差異：
- amd64 不提供 OpenJDK 10
- 由於 mise 目前的錯誤，arm64 映像會略過安裝 swift

以下腳本展示如何在本機約略重現 Codex 中的 `setup` 環境：

```sh
# See below for environment variable options.
# This script mounts the current directory similar to how it would get cloned in.
docker run --rm -it \
    -e CODEX_ENV_PYTHON_VERSION=3.12 \
    -e CODEX_ENV_NODE_VERSION=20 \
    -e CODEX_ENV_RUST_VERSION=1.87.0 \
    -e CODEX_ENV_GO_VERSION=1.23.8 \
    -e CODEX_ENV_SWIFT_VERSION=6.2 \
    -e CODEX_ENV_RUBY_VERSION=3.4.4 \
    -e CODEX_ENV_PHP_VERSION=8.4 \
    -v $(pwd):/workspace/$(basename $(pwd)) -w /workspace/$(basename $(pwd)) \
    ghcr.io/openai/codex-universal:latest
```

`codex-universal` 包含設定腳本，會尋找 `CODEX_ENV_*` 環境變數並據此設定對應的語言版本。

### 使用 Docker Compose 執行

本儲存庫提供 [`docker-compose.yml`](docker-compose.yml)，作為上述 `docker run` 指令的等效方式。它會將 `./workspace` 掛載至 `/workspace`、將其設為工作目錄、透過具名卷 `codex-config` 掛載至 `/root/.codex` 以持久化 Codex 設定，並啟動互動式 shell：

```sh
docker compose run --rm codex-universal
```

若要改在背景啟動服務（不使用一次性的 `run` 指令）：

```sh
docker compose up -d
```

語言版本預設採用 `docker run` 範例中的數值，可透過環境變數（行內設定或 `.env` 檔案）覆寫。本儲存庫提供範本：

```sh
cp .env.example .env
```

編輯 `.env` 以變更 Compose 使用的版本，或直接行內覆寫：

```sh
CODEX_ENV_PYTHON_VERSION=3.13 CODEX_ENV_NODE_VERSION=22 docker compose run --rm codex-universal
```

具名卷 `codex-config` 會在容器重新啟動與重建時保留 `~/.codex`（包含 `config.toml` 與 `auth.json`）。執行 `docker compose down -v` 可連同已儲存的設定一併移除。

若要在執行中的容器內開啟 Codex CLI，請使用 [`start-up.sh`](start-up.sh)。它會在需要時啟動服務，並執行 `docker compose exec`：

```sh
./start-up.sh
```

所有參數都會轉傳給 `codex` 指令：

```sh
./start-up.sh --help
```

### 設定語言執行環境

可設定以下環境變數來配置執行環境安裝。請注意僅支援有限的部分版本（如下表所示）：

| 環境變數       | 說明                | 支援版本                               | 附加套件                                                  |
| -------------------------- | -------------------------- | ------------------------------------------------ | -------------------------------------------------------------------- |
| `CODEX_ENV_PYTHON_VERSION` | 要安裝的 Python 版本  | `3.10`, `3.11.12`, `3.12`, `3.13`, `3.14.0`        | `pyenv`, `poetry`, `uv`, `ruff`, `black`, `mypy`, `pyright`, `isort` |
| `CODEX_ENV_NODE_VERSION`   | 要安裝的 Node.js 版本 | `18`, `20`, `22`                                 | `corepack`, `yarn`, `pnpm`, `npm`                                    |
| `CODEX_ENV_RUST_VERSION`   | 要安裝的 Rust 版本    | `1.83.0`, `1.84.1`, `1.85.1`, `1.86.0`, `1.87.0`, `1.88.0`, `1.89.0`, `1.90`, `1.91.1`, `1.92.0`, `1.93.0`, `1.94.0`, `1.95.0` |                                                                      |
| `CODEX_ENV_GO_VERSION`     | 要安裝的 Go 版本      | `1.22.12`, `1.23.8`, `1.24.3`, `1.25.1`           |                                                                      |
| `CODEX_ENV_SWIFT_VERSION`  | 要安裝的 Swift 版本   | `5.10`, `6.1`, `6.2`                              |                                                                      |
| `CODEX_ENV_RUBY_VERSION`   | 要安裝的 Ruby 版本  | `3.2.3`, `3.3.8`, `3.4.4`                |                                                                      |
| `CODEX_ENV_PHP_VERSION`   | 要安裝的 PHP 版本  | `8.4`, `8.3`, `8.2`                |                                                                      |
| `CODEX_ENV_JAVA_VERSION`   | 要安裝的 JDK 版本  | `25`, `24`, `23`, `22`, `21`, `17`, `11`                |                                                                      |



## 包含內容

除了上表列出的套件之外，亦安裝以下套件：

- `bun`：1.2.10
- `bazelisk` / `bazel`
- `erlang`：27.1.2
- `elixir`：1.18.3

完整安裝套件細節請參閱 [Dockerfile](Dockerfile)。

## 貢獻

請參閱 [CONTRIBUTING.md](CONTRIBUTING.md)。
