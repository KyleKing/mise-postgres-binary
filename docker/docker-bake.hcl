# Docker Buildx Bake configuration for testing mise-postgres-binary
#
# Usage:
#   docker buildx bake                    # Build all default targets
#   docker buildx bake --print            # Show resolved configuration
#   docker buildx bake debian             # Build all debian targets
#   docker buildx bake alpine-pg<major>        # Build specific target
#   docker buildx bake --set *.platform=linux/arm64  # Override platform
#
# To build and run tests:
#   docker buildx bake debian-pg<major> && docker run --rm mise-postgres-debian-pg<major>

variable "PG_VERSIONS" {
  default = {
    pg15 = "15.20.0"
    pg19 = "19.0.0"
  }
}

variable "PG_KEYS" {
  default = keys(PG_VERSIONS)
}

variable "PG_OLDEST" {
  default = PG_KEYS[0]
}

variable "PLATFORMS" {
  default = {
    amd64 = "linux/amd64"
    arm64 = "linux/arm64"
  }
}

function "make_tag" {
  params = [distro, version_key, arch]
  result = arch == "amd64" ? "mise-postgres-${distro}-${version_key}" : "mise-postgres-${distro}-${arch}-${version_key}"
}

function "cache_config" {
  params = []
  result = {
    cache-from = ["type=gha"]
    cache-to   = ["type=gha,mode=max"]
  }
}

target "_base" {
  context    = "."
  pull       = true
  cache-from = cache_config().cache-from
  cache-to   = cache_config().cache-to
  secret     = ["id=github_token,env=GITHUB_TOKEN"]
}

target "_debian" {
  inherits   = ["_base"]
  dockerfile = "docker/Dockerfile.debian"
  platforms  = [PLATFORMS.amd64]
}

target "_alpine" {
  inherits   = ["_base"]
  dockerfile = "docker/Dockerfile.alpine"
  platforms  = [PLATFORMS.amd64]
}

group "debian" {
  targets = [for pg in PG_KEYS : "debian-${pg}"]
}

target "debian_pg" {
  name     = "debian-${pg}"
  matrix   = { pg = PG_KEYS }
  inherits = ["_debian"]
  args     = { POSTGRES_VERSION = PG_VERSIONS[pg] }
  tags     = [make_tag("debian", pg, "amd64")]
}

group "alpine" {
  targets = [for pg in PG_KEYS : "alpine-${pg}"]
}

target "alpine_pg" {
  name     = "alpine-${pg}"
  matrix   = { pg = PG_KEYS }
  inherits = ["_alpine"]
  args     = { POSTGRES_VERSION = PG_VERSIONS[pg] }
  tags     = [make_tag("alpine", pg, "amd64")]
}

group "arm64" {
  targets = ["debian-arm64-${PG_OLDEST}", "alpine-arm64-${PG_OLDEST}"]
}

target "debian_arm64_pg" {
  name      = "debian-arm64-${pg}"
  matrix    = { pg = [PG_OLDEST] }
  inherits  = ["_debian"]
  args      = { POSTGRES_VERSION = PG_VERSIONS[pg] }
  platforms = [PLATFORMS.arm64]
  tags      = [make_tag("debian", pg, "arm64")]
}

target "alpine_arm64_pg" {
  name      = "alpine-arm64-${pg}"
  matrix    = { pg = [PG_OLDEST] }
  inherits  = ["_alpine"]
  args      = { POSTGRES_VERSION = PG_VERSIONS[pg] }
  platforms = [PLATFORMS.arm64]
  tags      = [make_tag("alpine", pg, "arm64")]
}

group "default" {
  targets = ["debian", "alpine"]
}

group "all" {
  targets = ["debian", "alpine", "arm64"]
}

group "ci" {
  targets = ["debian-${PG_OLDEST}", "alpine-${PG_OLDEST}"]
}
