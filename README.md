# AI Tweaker for Homebrew

Install [AI Tweaker](https://github.com/korolevevgo-hub/AI-Tweaker) on macOS. The desktop app and local MCP server work independently. Running either command adds this tap and trusts the named package.

## Desktop app

```sh
brew install --cask korolevevgo-hub/tap/ai-tweaker
```

Homebrew selects the Apple silicon or Intel DMG and verifies the SHA-256 checksum. If you already have a manual copy in Applications, keep only one installation. Homebrew will stop if the destination is occupied.

Open **AI Tweaker** in Applications. Apple has not notarized this build. Read the [first-launch guide](https://korolevevgo-hub.github.io/AI-Tweaker/#launch-macos) if macOS cannot verify the developer. Stop if macOS reports malware, damage, or an organization policy block.

## Read-only MCP server

```sh
brew install korolevevgo-hub/tap/ai-tweaker-mcp
ai-tweaker-mcp --config mcp
```

The second command prints a JSON entry with a stable executable path. Add just the `ai-tweaker` entry to a client that accepts `mcpServers`. For a client with a command field, paste the output of `echo "$(brew --prefix)/bin/ai-tweaker-mcp"` and leave arguments empty.

For Codex, you can register the server directly instead.

```sh
codex mcp add ai-tweaker -- "$(brew --prefix)/bin/ai-tweaker-mcp"
codex mcp get ai-tweaker
```

Restart the client and ask it to call AI Tweaker’s `get_capabilities`. Expect six read-only tools. The client starts the server over stdio on demand. No background service or extra API key is required. The server runs on the machine where you installed it. The client can share reports with its model.

Homebrew installs the server without changing client settings or adding skills. If a client already uses an [AI Tweaker plugin](https://github.com/korolevevgo-hub/AI-Tweaker/blob/main/extensions/INSTALL.md), it has a server already. Register only one copy per client. On Intel Macs, Homebrew may need to compile dependencies from source.

## Upgrade or remove

Run the command for each package you use. Restart the app or MCP client after an upgrade.

```sh
brew update
brew upgrade --cask ai-tweaker
brew upgrade ai-tweaker-mcp
```

Before removing the MCP server, disconnect it in each client. For the manual Codex registration above, run `codex mcp remove ai-tweaker`.

```sh
brew uninstall --cask ai-tweaker
brew uninstall ai-tweaker-mcp
```

## How this tap updates

[Sync stable AI Tweaker releases](https://github.com/korolevevgo-hub/homebrew-tap/actions/workflows/update.yml) checks GitHub Releases every four hours. Maintainers can run it on demand from the Actions tab. GitHub may pause scheduled jobs after 60 days without repository activity. Re-enable the workflow and run it manually if needed.

The first cask uses v1.0.1. That release predates the MCP server, so the first formula uses [the reviewed source for MCP 0.2.0](https://github.com/korolevevgo-hub/AI-Tweaker/commit/467a02588ed508e41ab2934b8be04e609fa8bf7f). Subsequent stable, immutable releases update both recipes together.

The updater checks the two DMGs against GitHub asset digests and their checksum files. It resolves the release tag to a commit, checks the server version, and pins the source archive by SHA-256. A new desktop release with the same MCP version increments the formula revision. Prereleases and downgrades never replace the stable packages.

Homebrew provides Python 3.14 and cryptography. The other Python wheels are locked by URL and SHA-256 for each architecture. Changes to the MCP or tomlkit pins refresh that lock. An unexpected change to the runtime requirements stops the update for review.

Run the offline checks from the tap root with `python3 -m unittest discover -s scripts`. Run `python3 scripts/update.py` with Python 3.14 and pip to prepare a local update for review.
