# mise-postgres-binary

mise backend plugin for installing PostgreSQL from pre-built binaries. Fast cross-platform installs with SHA256 verification and automatic PGDATA setup -- no compiler toolchain needed unless you opt into `extensions`. Use a source-build plugin like [mise-postgres](https://github.com/mise-plugins/mise-postgres) if you need custom `./configure` options.

## Alternatives

This plugin is optimized for fast installs using pre-built binaries from [theseus-rs/postgresql-binaries](https://github.com/theseus-rs/postgresql-binaries). Consider an alternative if you need PostgreSQL extensions or run into binary compatibility issues (e.g., [missing OpenSSL](https://github.com/theseus-rs/postgresql-binaries/issues/20)), need extensions, are already using a different tool, etc.:

- **mise-nix** (`mise use nix:postgresql_17`). Requires experimental nix backend (https://github.com/jbadeau/mise-nix) and supports defining extensions
- **conda** (`mise use conda:postgresql@17`). For extensions, you will need to manage a conda environment (`conda install postgresql pgvector`) unless supported by mise's conda backend (https://mise.jdx.dev/dev-tools/backends/conda.html)
- **mise-postgres** ([mise-plugins/mise-postgres](https://github.com/mise-plugins/mise-postgres) - fork of asdf package). Builds PostgreSQL from source and supports custom `./configure` options and extension compilation
- **agua registry** may be possible to configure (see https://github.com/jdx/mise/discussions/4495 and https://github.com/jdx/mise/discussions/3979#discussioncomment-11770479)

## Installation

```bash
# Install the backend plugin
mise plugin install postgres-binary https://github.com/kyleking/mise-postgres-binary

# Use in your project
mise use postgres-binary:postgres@14.20.0

# PostgreSQL is now available
postgres --version
psql --version
```

## Usage

### Basic Usage

```bash
# Install a specific PostgreSQL version
mise install postgres-binary:postgres@14.20.0

# Use in current directory
cd my-project
mise use postgres-binary:postgres@14.20.0

# Start PostgreSQL
mise exec -- pg_ctl start -D $PGDATA
```

### Environment Variables

The plugin automatically sets up:

- `PGDATA`: PostgreSQL data directory (auto-initialized with `initdb`)
- `PATH`: Includes PostgreSQL bin directory
- `LD_LIBRARY_PATH`: PostgreSQL lib directory (Linux)
- `DYLD_LIBRARY_PATH`: PostgreSQL lib directory (macOS)
- `PGHOME`: PostgreSQL installation directory

### Extensions

Opt in to building a pinned extension into the install. This needs `git`, `make`, and a C compiler (Xcode Command Line Tools or build-essential), is not supported on Windows, and a failed build fails the install.

```toml
[tools]
"postgres-binary:postgres" = { version = "17.10.0", extensions = ["pgvector@0.8.2"] }
```

Supported: `pg_cron@1.6.7`, `pg_repack@1.5.3` (also installs the `pg_repack` client into `bin/`), and `pgvector@0.8.2`. On Linux, pg_repack links against readline, zlib, OpenSSL, lz4, and zstd, so install their `-dev` packages. The plugin checks the cloned tag against a commit hash pinned in [hooks/lib.lua](hooks/lib.lua). On macOS the build passes `-isysroot` because the prebuilt server records an SDK the machine may not have.

mise skips a version that is already installed, so changing `extensions` does not rebuild it. Run `mise install --force postgres-binary:postgres` to rebuild.

### Database Initialization

The plugin automatically runs `initdb` on first installation, creating a database cluster in `$PGDATA`.

Set `MISE_POSTGRES_BINARY_SKIP_INITDB=1` to skip it, for example in a Docker build that runs as root (`initdb` refuses to run as root) and should not bake a data directory into the image.

### Version Caching

mise caches available version lists (~1 hour default TTL). The plugin adds an
ETag-based HTTP cache layer (12-hour TTL) at XDG-compliant paths to further
reduce GitHub API calls.

- Override TTL: `export MISE_POSTGRES_BINARY_CACHE_TTL=3600` (seconds; 0 disables)
- Clear mise cache: `mise cache clear`

## Supported Platforms

Binaries are sourced from [theseus-rs/postgresql-binaries](https://github.com/theseus-rs/postgresql-binaries). See [their releases](https://github.com/theseus-rs/postgresql-binaries/releases) for the latest supported versions and platforms.

| Platform | Architecture | Target Triple |
|----------|--------------|---------------|
| macOS | Intel (x86_64) | `x86_64-apple-darwin` |
| macOS | Apple Silicon (M1/M2) | `aarch64-apple-darwin` |
| Linux | x86_64 (glibc) | `x86_64-unknown-linux-gnu` |
| Linux | ARM64 (glibc) | `aarch64-unknown-linux-gnu` |
| Linux | x86_64 (musl) | `x86_64-unknown-linux-musl` |
| Linux | ARM64 (musl) | `aarch64-unknown-linux-musl` |
| Windows | x86_64 | `x86_64-pc-windows-msvc` |

### Checksums

The expected SHA256 comes from the release's `.sha256` asset, fetched through the GitHub release-asset API (`api.github.com`) rather than the `github.com/.../releases/download` URL. Set `GITHUB_TOKEN` (or `GH_TOKEN`) to raise the API rate limit; the token goes only to `api.github.com` and is dropped on the redirect to asset storage.

### System Dependencies

SHA256 checksum verification requires platform-specific tools:

**Unix/Linux/macOS:**
- `sha256sum` (GNU coreutils) OR `shasum` (macOS/BSD)
- `awk` (standard on all systems)

**Windows:**
- **Recommended:** PowerShell (included in all modern Windows versions)
  - Supports full checksum verification via `Get-FileHash` cmdlet
- **Alternative:** Git Bash, MSYS2, or other Unix-like shells
  - File operations will use Unix commands
  - Checksum verification automatically skipped (PowerShell required for verification)
  - May have better compatibility in CI/CD environments

**Skip Checksum Validation (Not Recommended):**

On Unix systems, if hash tools are unavailable, you can skip checksum verification:

```sh
export MISE_POSTGRES_BINARY_SKIP_CHECKSUM=1
```

**WARNING**: Skipping checksum validation is insecure and not recommended. Use only in trusted environments where hash tools cannot be installed.

## Troubleshooting

### Debug Installation Issues

Enable detailed diagnostic output:

```bash
# Show all diagnostic information
MISE_DEBUG=1 mise install postgres-binary:postgres@14.20.0

# Save output for bug reports
MISE_DEBUG=1 mise install postgres-binary:postgres@14.20.0 2>&1 | tee debug.log
```

### Unsupported Platform

If you see the "Unsupported platform" error, check:

1. Your OS and architecture: `uname -s` and `uname -m`
2. Available platforms in [theseus-rs releases](https://github.com/theseus-rs/postgresql-binaries/releases)
3. Consider using the source-based [mise-postgres](https://github.com/mise-plugins/mise-postgres) plugin

### SHA256 Verification Failed

This usually indicates a corrupted download. Try:

1. Remove the installation: `mise uninstall postgres-binary:postgres@<version>`
2. Clear mise cache: `rm -rf ~/.local/share/mise/downloads/postgres-binary*`
3. Reinstall: `mise install postgres-binary:postgres@<version>`

If hash tools are unavailable in your environment, you can skip validation (insecure):

```sh
export MISE_POSTGRES_BINARY_SKIP_CHECKSUM=1
mise install postgres-binary:postgres@<version>
```

### Database Already Initialized

If you see "PGDATA directory already exists", the database cluster is already initialized. This is normal and safe.

### PostgreSQL Won't Start

Check logs and port availability:

```sh
cat /tmp/postgres.log
lsof -i :5432
pg_ctl start -D "$PGDATA" -o "-p 5433" -l /tmp/postgres.log # Use alternate port
```

## Contributing

See [CONTRIBUTING.md](docs/CONTRIBUTING.md) for development setup and guidelines.

## Credits

- Binaries provided by [theseus-rs/postgresql-binaries](https://github.com/theseus-rs/postgresql-binaries)
- Plugin template from [mise-backend-plugin-template](https://github.com/jdx/mise-backend-plugin-template)
- Inspired by [mise-postgres](https://github.com/mise-plugins/mise-postgres)
