# SPDX-FileCopyrightText: Copyright (c) 2026 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
#
# MiniMax Code (mcode) backend variant of generator.Dockerfile.
# Based on node:22-bookworm-slim; installs @minimax-ai/code at the pinned version.

FROM node:22-bookworm-slim

ARG MCODE_VERSION=0.8.9

RUN test -n "$MCODE_VERSION" \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
        file \
        gh \
        git \
        git-lfs \
        jq \
        tar \
        unzip \
        wget \
        python3 \
        make \
        g++ \
    && npm install --global "@minimax-ai/code@${MCODE_VERSION}" \
        --registry=https://registry.npmjs.org/ \
        --ignore-scripts=false \
        --include=optional \
        --allow-scripts=@minimax-ai/code,better-sqlite3 \
    && npm cache clean --force \
    && rm -rf /var/lib/apt/lists/* /root/.npm \
    && mcode --version

WORKDIR /workspace

ENTRYPOINT ["mcode"]
