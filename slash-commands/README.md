# Slash commands

Run this example from `slash-commands/` after the [shared setup](../README.md#setup). Install the app in the test guild with `bot` and `applications.commands`. The invoking member needs **View Channel** and **Use Application Commands** in the test channel and must be allowed to use the installed command. The bot needs no elevated permissions: the reply is an interaction callback, not a regular channel message.

Leave **Interactions Endpoint URL** unset so Discord sends interactions through the [Gateway](https://docs.discord.com/developers/interactions/receiving-and-responding#receiving-an-interaction). The client requests no Gateway intents; `INTERACTION_CREATE` is not gated by an intent.

Export `DISCORD_BOT_TOKEN`, `DISCORD_APPLICATION_ID` from the app's General Information page (not the bot user ID), and `DISCORD_TEST_GUILD_ID` (see [environment template](.env.example)).

```sh
swift run slash-commands --register
swift run slash-commands --run
```

`--register` writes one command to the test guild. It refuses to replace an existing slash command of the same name unless you pass `--register --allow-replace`. It does not overwrite the entire guild command list or touch global commands. Do not run multiple registration processes for the same app and guild at once.

`--run` reads the registration, binds its ID to the handler, and opens the Gateway without writing command definitions. Invoke `/silicord-example-ping` in the test guild. Only the invoking user sees the `pong` reply. Press Ctrl-C or send SIGTERM to stop the interaction session and close the Gateway. The registered command remains installed.

## Try an embed-only reply

To keep the same command and visibility but send an embed instead of plain text, replace the `responder.reply` line in the handler with:

```swift
let embed = try DiscordOutboundEmbed(title: "pong", description: "The bot is responding.")
_ = try await responder.replyWithMessage(.init(embeds: [embed]), visibility: .ephemeral)
```

Restart `--run` after rebuilding. The command definition is unchanged, so you do not need to register again.
