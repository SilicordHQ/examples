# Silicord examples engineering agreements

- Keep each example a standalone SwiftPM executable with its own README, environment template, and lockfile. Use Swift 6.4, macOS 26.6 or later, and Apple Silicon (arm64).
- Use the public API of the exact Silicord release pinned in the manifests. Check the release tag rather than framework main. Do not add dependencies beyond Silicord or couple examples to each other.
- Prefer typed APIs, structured concurrency, and concise code. Scope Discord requests to disposable test resources. Request only the permissions and Gateway intents each action needs. Document and explicitly gate destructive operations.
- Read credentials from the process environment. Never read local credential files during verification or include tokens, private messages, or raw Discord errors in output, examples, or commits.
- Resolve and build each package independently in debug and release with `-Xswiftc -warnings-as-errors`. Check the pin, arm64 binaries, minimum macOS version, documentation links, and credential exclusions. Verify CLI behavior without contacting Discord.
- Follow the organization [contribution guide](https://github.com/SilicordHQ/.github/blob/main/CONTRIBUTING.md), [Code of Conduct](https://github.com/SilicordHQ/.github/blob/main/CODE_OF_CONDUCT.md), and [Security Policy](https://github.com/SilicordHQ/.github/blob/main/SECURITY.md). Use Conventional Commits and keep work scoped to this repository.
