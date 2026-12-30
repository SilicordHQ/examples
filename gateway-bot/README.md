# Gateway bot

Run this example from `gateway-bot/` after the [shared setup](../README.md#setup). Install the app with the `bot` scope. Give the bot **View Channel** and **Send Messages** in one test text channel. It does not need Read Message History.

Enable **Message Content Intent** on the application's **Bot** page. The Gateway client requests only `.guildMessages` and `.messageContent`: one receives message events, and the other makes the text of ordinary guild messages available. See [Gateway intents](https://docs.discord.com/developers/events/gateway#gateway-intents).

Export `DISCORD_BOT_TOKEN` and the decimal test channel ID as `DISCORD_TEST_CHANNEL_ID` (see [environment template](.env.example)).

```sh
swift run gateway-bot --run
```

After the bot prints that it is ready, send `!ping` as a user in that channel. The bot sends `pong` and ignores other channels, other text, bot messages, and webhook messages. Press Ctrl-C or send SIGTERM to cancel the event loop and let Silicord close the Gateway connection before the process exits.
