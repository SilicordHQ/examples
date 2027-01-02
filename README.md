# Silicord examples

Standalone SwiftPM examples for [Silicord v0.5.0](https://github.com/SilicordHQ/silicord/releases/tag/v0.5.0). Each directory has its own manifest, lockfile, source, and environment template. Silicord is the only package dependency.

| Example | What it demonstrates |
| --- | --- |
| [Gateway bot](gateway-bot/README.md) | Listen for new guild messages and reply to `!ping` in one channel. |
| [Slash commands](slash-commands/README.md) | Register one guild command and handle it over the Gateway with an ephemeral reply. |
| [Message history](message-history/README.md) | Page through message history, edit a bot-authored message, update an embed, and add and read reactions. |
| [Guild management](guild-management/README.md) | Inspect guild resources, create a channel and role, assign the role to a member, and opt in to rename or cleanup operations. |

## Setup

1. Use an Apple Silicon Mac (arm64) running macOS 26.6 or later with an Xcode toolchain that includes Swift 6.4 or later. Run natively, not under Rosetta. Check with `uname -m`, `sw_vers -productVersion`, and `swift --version`.
2. Clone the repository and enter the example directory you want to run:

   ```sh
   git clone https://github.com/SilicordHQ/examples.git silicord-examples
   cd silicord-examples/gateway-bot
   ```

3. For a live run, create a dedicated test app in the [Discord Developer Portal](https://discord.com/developers/applications) and install the bot into a disposable test guild. Use an ordinary guild text channel where needed. Enable Developer Mode in Discord to copy IDs, and grant only the permissions in the example's README. Do not grant Administrator.
4. Inject the raw bot token (without `Bot `) from a secret manager or read it in a private zsh session with tracing off:

   ```zsh
   read -rs 'DISCORD_BOT_TOKEN?Bot token: '
   printf '\n'
   export DISCORD_BOT_TOKEN
   ```

   Set the IDs from the example's `.env.example` in the same shell. The examples read the process environment; SwiftPM does not load `.env` files. Never paste a token into a shell command, arguments, or a tracked file. Run `unset DISCORD_BOT_TOKEN` when finished. Run only one Gateway example at a time per bot token.

Check the selected example's README before running it. If Discord returns HTTP 401, check the token. For 403, check the bot's permissions, channel overrides, and role hierarchy. If a write is interrupted or fails after being sent, inspect Discord before retrying: the change may have succeeded.

## Verify without Discord

From any example directory, with no bot credentials loaded:

```sh
swift package resolve
swift build -c debug -Xswiftc -warnings-as-errors
swift build -c release -Xswiftc -warnings-as-errors
swift run --skip-build gateway-bot --help
```

Replace `gateway-bot` with the name of the selected example. Building and exercising the executable's help and local argument checks does not contact Discord. Live Gateway and REST behavior are not covered by these checks.

## Resources

- [Discord community](https://discord.gg/Pe9BpwgtZr) for questions and discussion
- [Bot template](https://github.com/SilicordHQ/bot-template) to start your own bot, or the [community bot](https://github.com/SilicordHQ/community-bot) for a complete implementation
- [Silicord documentation](https://silicord.netlify.app/) and [v0.5.0 API guide](https://github.com/SilicordHQ/silicord/blob/v0.5.0/README.md)
- [Discord bot setup](https://silicord.netlify.app/bot-setup/) and [Discord permission reference](https://docs.discord.com/developers/topics/permissions)
- [Support](https://github.com/SilicordHQ/.github/blob/main/SUPPORT.md), [Code of Conduct](https://github.com/SilicordHQ/.github/blob/main/CODE_OF_CONDUCT.md), and [Security Policy](https://github.com/SilicordHQ/.github/blob/main/SECURITY.md)
- [MIT License](LICENSE)
