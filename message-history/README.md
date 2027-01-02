# Message history, embeds, editing, and reactions

Run this example from `message-history/` after the [shared setup](../README.md#setup). Install the bot with the `bot` scope. Export `DISCORD_BOT_TOKEN` and `DISCORD_TEST_CHANNEL_ID` for an ordinary test guild text channel (see [environment template](.env.example)). The example uses REST only, with no Gateway or privileged intents.

| Action | Bot permissions in the test channel | Expected behavior |
| --- | --- | --- |
| `--history` | View Channel, Read Message History | Prints up to two pages of five message IDs. The second uses the oldest ID from the first page as a `.before` cursor. It does not print message content or write to Discord. |
| `--write-demo` | View Channel, Read Message History, Send Messages, Add Reactions | Posts one message, edits that message to add `(edited)`, adds 👍, and prints the size of the first page of reaction users (normally one). |
| `--embed-demo` | View Channel, Send Messages, Embed Links | Creates one embed-only status message and replaces its embed to show the example job finishing. No job actually runs. |

```sh
swift run message-history --history
swift run message-history --write-demo
swift run message-history --embed-demo
```

In `--embed-demo`, `.value([finished])` replaces the entire embed list without editing the text. To remove the only embed, supply new text in the same edit and use `.value([])`. Mention parsing is disabled by default.

Both demos edit only the message they create and leave it in the channel. Neither needs **Manage Messages**. Each run creates a new message; check the channel before retrying an interrupted write. See the [Silicord REST guide](https://silicord.netlify.app/guides/rest/).
