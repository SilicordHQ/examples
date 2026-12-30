import Darwin
import Foundation
import Silicord

@main
struct GatewayBot {
    static func main() async {
        let usage = "Usage: swift run gateway-bot --run"
        let arguments = Array(CommandLine.arguments.dropFirst())
        if arguments == ["--help"] {
            print(usage)
            return
        }
        guard arguments == ["--run"] else { fail(usage) }

        let environment = ProcessInfo.processInfo.environment
        guard let token = environment["DISCORD_BOT_TOKEN"], !token.isEmpty,
              let channel = environment["DISCORD_TEST_CHANNEL_ID"].flatMap(ChannelID.init),
              channel.rawValue != 0 else {
            fail("Set DISCORD_BOT_TOKEN and a nonzero decimal DISCORD_TEST_CHANNEL_ID.")
        }

        do {
            let bot = try DiscordClient(botToken: token, intents: [.guildMessages, .messageContent])
            try await withShutdownSignals {
                try await bot.withEvents { events in
                    for try await event in events {
                        switch event.payload {
                        case .ready:
                            print("Ready. Send !ping in the test channel. Press Ctrl-C to stop.")
                        case .messageCreate(let created):
                            let message = created.message
                            guard created.guildID != nil, message.channelID == channel,
                                  case .user = message.author.id, message.author.isBot != true,
                                  message.content == "!ping" else { continue }
                            _ = try await bot.rest.createMessage("pong", in: channel)
                        default:
                            break
                        }
                    }
                }
            }
        } catch is CancellationError {
            return
        } catch let error as DiscordAPIError {
            fail("Discord returned HTTP \(error.statusCode).")
        } catch {
            fail("The bot stopped. Check the token, Message Content Intent, and Gateway access.")
        }
    }

    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data((message + "\n").utf8))
        exit(EXIT_FAILURE)
    }
}
