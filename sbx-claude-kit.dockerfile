# content recipe for sbx-claude-kit: ships node.js as an overlay on /usr/local,
# copied from the official node image.
# node needs libatomic.so.1, which the sbx claude base lacks: it is bundled in
# lib/ and found through an $ORIGIN rpath on the node binary.
ARG NODE_VERSION
FROM node:${NODE_VERSION}-trixie-slim AS node
ARG NODE_VERSION
RUN apt-get update && apt-get install -y --no-install-recommends patchelf \
 && cp -L "$(find /usr/lib -name libatomic.so.1 | head -n1)" /usr/local/lib/libatomic.so.1 \
 && patchelf --set-rpath '$ORIGIN/../lib' /usr/local/bin/node \
 && rm -rf /usr/local/bin/docker-entrypoint.sh /usr/local/bin/yarn* /usr/local/lib/node_modules/corepack \
 && node -v | grep -qx "v${NODE_VERSION}"

# overlay: only bin/ and lib/ under /usr/local, root-owned.
FROM scratch
COPY --from=node --chown=0:0 /usr/local/bin /usr/local/bin
COPY --from=node --chown=0:0 /usr/local/lib /usr/local/lib
