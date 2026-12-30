import Darwin
import Foundation
import Silicord

@main
struct MessageHistory {
    static func main() async {
        let usage = "Usage: swift run message-history --history | --write-demo"
        let arguments = Array(CommandLine.arguments.dropFirst())
        if arguments == ["--help"] {
            print(usage)
            return
        }
        guard arguments == ["--history"] || arguments == ["--write-demo"] else { fail(usage) }

        let environment = ProcessInfo.processInfo.environment
        guard let token = environment["DISCORD_BOT_TOKEN"], !token.isEmpty,
              let channel = environment["DISCORD_TEST_CHANNEL_ID"].flatMap(ChannelID.init),
              channel.rawValue != 0 else {
            fail("Set DISCORD_BOT_TOKEN and a nonzero decimal DISCORD_TEST_CHANNEL_ID.")
        }

        do {
            let rest = try DiscordRESTClient(botToken: token)
            if arguments == ["--history"] {
                try await readHistory(in: channel, using: rest)
            } else {
                let target = try await rest.channel(channel)
                guard target.kind == .guildText else { fail("Choose an ordinary guild text channel.") }
                try await editAndReact(in: channel, using: rest)
            }
        } catch let error as DiscordAPIError {
            fail("Discord returned HTTP \(error.statusCode).")
        } catch {
            fail("The message operation failed. Check the token, channel, and permissions.")
        }
    }

    private static func readHistory(in channel: ChannelID, using rest: DiscordRESTClient) async throws {
        let newest = try await rest.messages(in: channel, limit: 5)
        print("Newest page: \(newest.map(\.id))")
        if let oldest = newest.last {
            let earlier = try await rest.messages(in: channel, cursor: .before(oldest.id), limit: 5)
            print("Older page: \(earlier.map(\.id))")
        }
    }

    private static func editAndReact(in channel: ChannelID, using rest: DiscordRESTClient) async throws {
        let message = try await rest.createMessage("Silicord message example", in: channel)
        print("Created message \(message.id).")

        let edit = DiscordMessageEdit(content: .value("Silicord message example (edited)"))
        _ = try await rest.editMessage(message.id, in: channel, with: edit)

        let emoji = DiscordReactionEmoji.unicode("👍")
        try await rest.createReaction(emoji, to: message.id, in: channel)
        let reactors = try await rest.reactionUsers(for: emoji, on: message.id, in: channel, limit: 5)
        print("Edited message \(message.id), added 👍, and read \(reactors.count) reaction users.")
    }

    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data((message + "\n").utf8))
        exit(EXIT_FAILURE)
    }
}
