# Message history, editing, and reactions

Run this example from `message-history/` after the [shared setup](../README.md#setup). Install the bot with the `bot` scope. Export `DISCORD_BOT_TOKEN` and `DISCORD_TEST_CHANNEL_ID` for an ordinary test guild text channel (see [environment template](.env.example)). The example uses REST only, with no Gateway or privileged intents.

| Action | Bot permissions in the test channel | Expected behavior |
| --- | --- | --- |
| `--history` | View Channel, Read Message History | Prints up to two pages of five message IDs. The second uses the oldest ID from the first page as a `.before` cursor. It does not print message content or write to Discord. |
| `--write-demo` | View Channel, Read Message History, Send Messages, Add Reactions | Posts one message, edits that message to add `(edited)`, adds 👍, and prints the size of the first page of reaction users (normally one). |

```sh
swift run message-history --history
swift run message-history --write-demo
```

The write demo does not edit existing messages and does not need **Manage Messages**. It leaves the edited message and reaction in the test channel. Each run creates a new message; check the channel before retrying an interrupted write. See the [Silicord REST guide](https://silicord.netlify.app/guides/rest/).
