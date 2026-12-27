## 0.4.1 (2026-12-27)

### Fix

- **ci**: pin commitizen-action by sha

## 0.4.0 (2026-12-12)

### Feat

- Add pg_cron and pg_repack extensions and a skip-initdb switch

## 0.3.7 (2026-12-02)

### Fix

- **ci**: pass GITHUB_TOKEN into docker test containers

## 0.3.6 (2026-12-02)

### Fix

- bump doneram to v3.2.2

## 0.3.5 (2026-12-02)

### Fix

- **ci**: satisfy actionlint in the versions step

## 0.3.4 (2026-12-02)

### Fix

- **ci**: derive docker bake targets and CI matrix from the pinned versions

## 0.3.3 (2026-11-06)

### Fix

- Stop warning about extensions on installed versions the project never requested (#18)

## 0.3.2 (2026-11-05)

### Fix

- Accept extension installs that predate the marker file (#17)

## 0.3.1 (2026-11-05)

### Fix

- Build extensions portably and flag a changed extensions option (#16)

## 0.3.0 (2026-11-05)

### Feat

- Build pinned pgvector via an extensions tool option (#15)

## 0.2.3 (2026-11-05)

### Fix

- fetch release checksums through the GitHub asset API

## 0.2.2 (2026-08-03)

### Fix

- **#11**: Reverse sort of artifact versions for mise latest

## 0.2.1 (2026-07-03)

### Fix

- update mise lockfile for CI

## 0.2.0 (2026-07-03)

### Feat

- replace Renovate config with a local Python script
- add middle PostgreSQL version to CI test matrix

### Fix

- set platform-specific library path env var in BackendExecEnv
- align setup-mise-plugin action to use mise-action@v4

### Refactor

- remove stale check_first=false workaround from hk.pkl

## 0.1.11 (2026-07-03)

### Fix

- update hk PKL packages from v1.34.0 to v1.49.0

## 0.1.10 (2026-02-05)

### Refactor

- cleanup logging output

## 0.1.9 (2026-01-31)

### Fix

- add support for protected directories and ci debugging

## 0.1.8 (2026-01-31)

### Fix

- use unix-style paths for Windows Git Bash

## 0.1.7 (2026-01-31)

### Fix

- resolve installation path

## 0.1.6 (2026-01-31)

### Fix

- require Powershell for Windows
- use vfox os.execute

### Refactor

- mostly give up on Windows?
- extract setup in CI
- split out scripts from Dockerfiles
- mount GH Token secretly and cache mise in CI

## 0.1.5 (2026-01-31)

### Fix

- use a temporary file on Windows

## 0.1.4 (2026-01-31)

### Fix

- check for OS type earlier and use OS Separator

### Refactor

- nest and rename .versions.json and de-duplicate changelogs

## 0.1.3 (2026-01-31)

## 0.1.2 (2026-01-31)

### Fix

- skip mac binaries on Windows because can't use pcall
- better utilize mise with test-install

### Refactor

- extract inner branch code

## 0.1.1 (2026-01-31)

### Fix

- don't wrap with pcall
- correct module discovery

## 0.1.0 (2026-01-31)

### Feat

- improve error handling
- support overriding the checksum

### Fix

- leverage fallbacks for Windows

### Refactor

- nest top-level files when possible for better organization

## 0.0.0 (2026-01-30)

### Feat

- improve error output on install
- implement version caching
- improve rate-limiting handling
- cleanup and improvements
- Initial mise-postgres-binary

### Fix

- add plugin versioning
- improve hash validation and coverage
- Windows compatibility and CI (#1)

### Refactor

- Windows-specific fixes
