# Installs PostgreSQL with extensions as root with initdb skipped, then runs it as a non-root user
# Usage: docker build -f docker/debian-extensions.Dockerfile -t mise-postgres-extensions . && docker run --rm mise-postgres-extensions
FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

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

COPY --from=jdxcode/mise:latest@sha256:dd4b1599cfb3b0d7c06ce8bb91e1bae6d54a871c9734daab45143dfcd176f8b9 /usr/local/bin/mise /usr/local/bin/mise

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
