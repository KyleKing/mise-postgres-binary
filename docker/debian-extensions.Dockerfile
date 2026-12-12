# Installs PostgreSQL with extensions as root with initdb skipped, then runs it as a non-root user
# Usage: docker build -f docker/debian-extensions.Dockerfile -t mise-postgres-extensions . && docker run --rm mise-postgres-extensions
FROM debian:trixie-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    liblz4-dev \
    libreadline-dev \
    libssl-dev \
    libxml2 \
    libxslt1.1 \
    libzstd-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

COPY --from=jdxcode/mise:latest /usr/local/bin/mise /usr/local/bin/mise

ENV MISE_DATA_DIR=/opt/mise \
    MISE_TRUSTED_CONFIG_PATHS=/opt/pg \
    MISE_POSTGRES_BINARY_SKIP_INITDB=1 \
    PATH="/opt/mise/shims:$PATH"

COPY . /opt/plugin
WORKDIR /opt/pg
RUN printf '[tools]\n"postgres-binary:postgres" = { version = "18.6.0", extensions = ["pgvector@0.8.2", "pg_cron@1.6.7", "pg_repack@1.5.3"] }\n' > mise.toml \
    && mise plugin link --force postgres-binary /opt/plugin \
    && mise install \
    && mise reshim \
    && test ! -e "$(mise where postgres-binary:postgres)/data" \
    && chmod -R a+rX /opt/mise /opt/pg

RUN useradd -m postgres
USER postgres
COPY --chown=postgres:postgres docker/test-debian-extensions.sh /home/postgres/test.sh
CMD ["bash", "/home/postgres/test.sh"]
