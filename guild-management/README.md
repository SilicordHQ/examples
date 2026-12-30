# Guild, channel, role, and member management

Run this example from `guild-management/` after the [shared setup](../README.md#setup). Use only a disposable test guild and install the bot with the `bot` scope. Export `DISCORD_BOT_TOKEN` and `DISCORD_TEST_GUILD_ID` for all actions. Set the additional variables for the action you choose (see [environment template](.env.example)). IDs are nonzero decimal Discord IDs.

| Action | Additional environment | Bot permissions | Expected behavior |
| --- | --- | --- | --- |
| `--inspect` | `DISCORD_TEST_MEMBER_ID` | Guild membership; View Channel for channels you want visible | Prints the guild ID, visible channel and role counts, and the selected member's role IDs. No writes. |
| `--create-channel` | None | Manage Channels | Creates a text channel named `silicord-example` and prints its ID. |
| `--create-role` | None | Manage Roles | Creates `Silicord Example` with zero guild-level permission bits and prints its ID. |
| `--assign-role` | `DISCORD_TEST_ROLE_ID`, `DISCORD_TEST_MEMBER_ID` | Manage Roles | Adds the demo role to the selected test member without replacing their other roles. |
| `--rename-guild --allow-destructive` | `DISCORD_TEST_GUILD_NAME` | Manage Server (API: Manage Guild) | Replaces the test guild's name. Save the original name if you want to restore it. |
| `--delete-channel --allow-destructive` | `DISCORD_TEST_CHANNEL_ID` | View Channel, Manage Channels on the demo channel | Permanently deletes the selected demo channel and its messages. |
| `--delete-role --allow-destructive` | `DISCORD_TEST_ROLE_ID` | Manage Roles | Permanently deletes the selected demo role and removes its assignments. |

Start by setting `DISCORD_TEST_MEMBER_ID` to the user ID of a consenting test member, then run:

```sh
swift run guild-management --inspect
```

To try writes, pass one of the actions above. For assignment and cleanup, export the exact ID printed by the corresponding create command. The app checks the demo name and type for a channel and verifies that it belongs to the configured guild. It checks that a role has the demo name, is unmanaged, and still has zero guild-level permission bits. These checks do not identify who originally created the resource; verify the IDs yourself. Do not add channel permission overrides to the demo role. Keep the bot's highest role above the demo role and grant management permissions only for the action you are trying.

This example uses REST only. Fetching a single member by ID does not require the privileged Guild Members intent. No action kicks or bans users. Creation does not automatically clean up; check existing resources before retrying. See the [Silicord guild resources guide](https://silicord.netlify.app/guides/guild-resources/).
