# Content recipe for sbx-claude-kit: ships Node.js as an overlay on /usr/local.
# Pinned release, per-arch sha256 verified against nodejs.org SHASUMS256.txt.
FROM debian:bookworm-slim AS node
ARG NODE_VERSION
ARG TARGETARCH
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*
RUN set -eu; \
    case "$TARGETARCH" in \
      amd64) arch=x64;   sha=a531f5c08156828506cb0db029ef0ed4c4411482a2961763bcb1408ff2dbc0c0 ;; \
      arm64) arch=arm64; sha=7fee839b2ac4e5f1ed4cf56c2e484b317e9ca8e06b7829fa10ba465a98251e67 ;; \
      *) echo "unsupported arch: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    f="node-v${NODE_VERSION}-linux-${arch}.tar.gz"; \
    curl -fsSLO "https://nodejs.org/dist/v${NODE_VERSION}/${f}"; \
    echo "${sha}  ${f}" | sha256sum -c -; \
    mkdir /out; tar -xzf "$f" -C /out --strip-components=1 --no-same-owner; \
    rm -rf /out/share /out/include /out/CHANGELOG.md /out/README.md /out/LICENSE; \
    /out/bin/node -v | grep -qx "v${NODE_VERSION}"

# Overlay: only bin/ and lib/ under /usr/local, root-owned.
FROM scratch
COPY --from=node --chown=0:0 /out/ /usr/local/
