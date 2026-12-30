import Darwin
import Foundation
import Silicord

@main
struct SlashCommands {
    static func main() async {
        let usage = "Usage: swift run slash-commands --register [--allow-replace] | --run"
        let arguments = Array(CommandLine.arguments.dropFirst())
        if arguments == ["--help"] {
            print(usage)
            return
        }
        let allowReplace = arguments == ["--register", "--allow-replace"]
        let register = arguments == ["--register"] || allowReplace
        guard register || arguments == ["--run"] else { fail(usage) }

        let environment = ProcessInfo.processInfo.environment
        guard let token = environment["DISCORD_BOT_TOKEN"], !token.isEmpty,
              let application = environment["DISCORD_APPLICATION_ID"].flatMap(ApplicationID.init),
              let guild = environment["DISCORD_TEST_GUILD_ID"].flatMap(GuildID.init),
              application.rawValue != 0, guild.rawValue != 0 else {
            fail("Set DISCORD_BOT_TOKEN, DISCORD_APPLICATION_ID, and DISCORD_TEST_GUILD_ID.")
        }

        do {
            let name = "silicord-example-ping"
            let definition = DiscordApplicationCommandDefinition(
                .chatInput(description: .init("Get an ephemeral pong")), name: .init(name)
            )
            let router = try DiscordCommandRouter(applicationID: application, routes: [
                .slash(definition, handlers: [.init { _, _, responder in
                    _ = try await responder.reply("pong", visibility: .ephemeral)
                }]),
            ])
            let client = try DiscordClient(botToken: token, intents: [])
            let commands = client.rest.applicationCommands(for: application)
            let scope = DiscordApplicationCommandScope.guild(guild)
            let records = try await commands.list(in: scope)
            let existing = records.first { $0.kind == .chatInput && $0.name == name }

            if register {
                guard existing == nil || allowReplace else {
                    fail("/\(name) already exists. Use --run, or --register --allow-replace to replace it.")
                }
                let command = try await commands.upsert(definition, in: scope)
                print("Registered /\(name) in test guild \(guild) (command \(command.id)).")
                return
            }

            guard let existing else { fail("Run with --register first.") }
            guard let registration = DiscordCommandRegistration(existing), registration.scope == scope else {
                fail("Discord did not return a registration for the test guild.")
            }
            let prepared = try router.prepare(registrations: [registration])
            try await withShutdownSignals {
                print("Connecting for /\(name). Press Ctrl-C to stop.")
                try await client.withInteractions(prepared) { session in
                    for await diagnostic in session.diagnostics {
                        print("Interaction diagnostic: \(diagnostic.kind)")
                    }
                }
            }
        } catch is CancellationError {
            return
        } catch let error as DiscordAPIError {
            fail("Discord returned HTTP \(error.statusCode).")
        } catch {
            fail("The command example failed. Check the token, application ID, and test guild setup.")
        }
    }

    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data((message + "\n").utf8))
        exit(EXIT_FAILURE)
    }
}
