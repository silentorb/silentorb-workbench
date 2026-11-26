# On-demand Bun toolbox for workbench scripts (see the `tools` Compose service).
FROM mcr.microsoft.com/devcontainers/base:debian

# git: repo ops from bump/tag scripts. python3: serve-static-site.sh and one-off scripts.
# jq: silentorb-agents pack/pack.sh dry-run.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl unzip git jq python3 \
 && rm -rf /var/lib/apt/lists/*

# Bun (pin matches packageManager in tome). Symlinked so login shells find it.
ENV BUN_INSTALL=/usr/local/bun
ENV PATH="${BUN_INSTALL}/bin:${PATH}"
RUN curl -fsSL https://bun.sh/install | bash -s "bun-v1.3.13" \
 && ln -sf /usr/local/bun/bin/bun /usr/local/bin/bun \
 && ln -sf /usr/local/bun/bin/bunx /usr/local/bin/bunx \
 && git config --system --add safe.directory '*'

USER vscode
WORKDIR /workspaces/silentorb-workbench
