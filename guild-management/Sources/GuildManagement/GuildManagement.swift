import Darwin
import Foundation
import Silicord

@main
struct GuildManagement {
    private enum Action: String {
        case inspect = "--inspect"
        case createChannel = "--create-channel"
        case createRole = "--create-role"
        case assignRole = "--assign-role"
        case renameGuild = "--rename-guild"
        case deleteChannel = "--delete-channel"
        case deleteRole = "--delete-role"

        var requiresConfirmation: Bool {
            switch self {
            case .renameGuild, .deleteChannel, .deleteRole: true
            default: false
            }
        }
    }

    private static let channelName = "silicord-example"
    private static let roleName = "Silicord Example"
    private static let reason = "Silicord guild management example"

    static func main() async {
        let usage = """
            Usage: swift run guild-management ACTION
              --inspect | --create-channel | --create-role | --assign-role
              --rename-guild --allow-destructive
              --delete-channel --allow-destructive
              --delete-role --allow-destructive
            """
        let arguments = Array(CommandLine.arguments.dropFirst())
        if arguments == ["--help"] {
            print(usage)
            return
        }
        guard let action = arguments.first.flatMap(Action.init(rawValue:)) else { fail(usage) }
        let expected = action.requiresConfirmation ? [action.rawValue, "--allow-destructive"] : [action.rawValue]
        guard arguments == expected else { fail(usage) }

        let environment = ProcessInfo.processInfo.environment
        guard let token = environment["DISCORD_BOT_TOKEN"], !token.isEmpty else {
            fail("Set DISCORD_BOT_TOKEN.")
        }
        let guild = requiredID(GuildID.self, "DISCORD_TEST_GUILD_ID", in: environment)

        do {
            let rest = try DiscordRESTClient(botToken: token)
            switch action {
            case .inspect:
                let user = requiredID(UserID.self, "DISCORD_TEST_MEMBER_ID", in: environment)
                let server = try await rest.guild(guild)
                let channels = try await rest.guildChannels(guild)
                let roles = try await rest.guildRoles(guild)
                let member = try await rest.guildMember(user, in: guild)
                print("Guild \(server.id): \(channels.count) visible channels, \(roles.count) roles.")
                print("Member \(member.user.id) has role IDs: \(member.roles)")

            case .createChannel:
                let channel = try await rest.createGuildChannel(
                    in: guild, with: .init(name: channelName, kind: .value(.guildText)), auditLogReason: reason
                )
                print("Created #\(channelName). DISCORD_TEST_CHANNEL_ID=\(channel.id)")

            case .createRole:
                guard let noPermissions = DiscordPermissionBits("0") else { fail("Invalid empty permission set.") }
                var settings = DiscordGuildRoleSettings(name: .value(roleName))
                settings.permissions = .value(noPermissions)
                let role = try await rest.createGuildRole(in: guild, with: settings, auditLogReason: reason)
                print("Created \(roleName). DISCORD_TEST_ROLE_ID=\(role.id)")

            case .assignRole:
                let user = requiredID(UserID.self, "DISCORD_TEST_MEMBER_ID", in: environment)
                let role = try await demoRole(in: guild, environment: environment, using: rest)
                try await rest.addGuildMemberRole(role, to: user, in: guild, auditLogReason: reason)
                print("Assigned role \(role) to member \(user).")

            case .renameGuild:
                guard let name = environment["DISCORD_TEST_GUILD_NAME"] else {
                    fail("Set DISCORD_TEST_GUILD_NAME to the desired test guild name.")
                }
                let updated = try await rest.modifyGuild(guild, with: .init(name: name), auditLogReason: reason)
                print("Renamed test guild \(updated.id).")

            case .deleteChannel:
                let id = requiredID(ChannelID.self, "DISCORD_TEST_CHANNEL_ID", in: environment)
                let channel = try await rest.channel(id)
                guard channel.guildID == guild, channel.kind == .guildText, channel.name == channelName else {
                    fail("Refusing to delete a channel that does not match the demo channel in the test guild.")
                }
                try await rest.deleteChannel(channel.id, auditLogReason: reason)
                print("Deleted demo channel \(channel.id).")

            case .deleteRole:
                let role = try await demoRole(in: guild, environment: environment, using: rest)
                try await rest.deleteGuildRole(role, in: guild, auditLogReason: reason)
                print("Deleted demo role \(role).")
            }
        } catch let error as DiscordAPIError {
            fail("Discord returned HTTP \(error.statusCode).")
        } catch {
            fail("The guild operation failed. Check the token, input, permissions, and role hierarchy.")
        }
    }

    private static func demoRole(
        in guild: GuildID, environment: [String: String], using rest: DiscordRESTClient
    ) async throws -> RoleID {
        let id = requiredID(RoleID.self, "DISCORD_TEST_ROLE_ID", in: environment)
        let role = try await rest.guildRole(id, in: guild)
        guard role.name == roleName, !role.isManaged, role.permissions.description == "0" else {
            fail("Refusing to change a role that does not match the zero-permission demo role.")
        }
        return role.id
    }

    private static func requiredID<Kind>(
        _ type: Snowflake<Kind>.Type, _ name: String, in environment: [String: String]
    ) -> Snowflake<Kind> {
        guard let id = environment[name].flatMap(type.init), id.rawValue != 0 else {
            fail("Set \(name) to a nonzero decimal Discord ID.")
        }
        return id
    }

    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data((message + "\n").utf8))
        exit(EXIT_FAILURE)
    }
}
