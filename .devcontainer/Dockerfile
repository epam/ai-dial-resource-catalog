# Two stages. `base` is everything the catalog tooling and an agent harness need and is what CI
# builds. `dev` adds the interactive extras for a developer container.
FROM python:3.14-slim AS base

# SHA-256 values are of the linux_amd64 archives (gh_<ver>_checksums.txt, terraform_<ver>_SHA256SUMS);
# update each together with its version.
ARG GH_VERSION=2.106.1
ARG GH_SHA256=1bbab1a7006c882dcfb729ea48dd592958b0a681b38da26692018f941955266d
ARG TERRAFORM_VERSION=1.17.0
ARG TERRAFORM_SHA256=c168cab7c637a8769fdb90089ddd19de701bc6ff8aca64dc2e2185fe46f59f67
# Pinned resolver (public epam/ai-dial-catalog-resolver); bump deliberately.
ARG RESOLVER_REF=0.1.1

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git jq unzip libatomic1 \
    && rm -rf /var/lib/apt/lists/*

# Node (for Claude Code), copied from the official image
COPY --from=node:26-slim /usr/local/bin/node /usr/local/bin/node
COPY --from=node:26-slim /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Claude Code is unpinned on purpose: it self-updates and is a developer convenience, not a build input.
RUN npm install -g @anthropic-ai/claude-code

# gh (GitHub CLI); authenticates from GH_TOKEN
RUN curl -fsSL -o /tmp/gh.tar.gz "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_amd64.tar.gz" \
    && echo "${GH_SHA256}  /tmp/gh.tar.gz" | sha256sum -c - \
    && tar -xz -C /usr/local/bin --strip-components=2 -f /tmp/gh.tar.gz "gh_${GH_VERSION}_linux_amd64/bin/gh" \
    && rm /tmp/gh.tar.gz

# terraform
RUN curl -fsSL -o /tmp/terraform.zip "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip" \
    && echo "${TERRAFORM_SHA256}  /tmp/terraform.zip" | sha256sum -c - \
    && unzip -q /tmp/terraform.zip terraform -d /usr/local/bin \
    && rm /tmp/terraform.zip

# The resolver and its deps (ruamel.yaml, jsonschema), which scripts/validate.py reuses.
# Needs Python >= 3.14. Lives outside the workspace so a bind mount cannot hide it.
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:${PATH}"
RUN python -m venv /opt/venv \
    && pip install -q "git+https://github.com/epam/ai-dial-catalog-resolver.git@${RESOLVER_REF}"

RUN useradd -m -s /bin/bash -u 1000 node
USER node
WORKDIR /workspaces


FROM base AS dev

USER root
RUN apt-get update && apt-get install -y --no-install-recommends sudo less \
    && rm -rf /var/lib/apt/lists/* \
    && echo "node ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/node

USER node
WORKDIR /workspaces
