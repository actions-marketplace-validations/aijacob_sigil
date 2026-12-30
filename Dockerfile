# sigil in a container: for CI runners and headless servers.
# Build:  docker build -t sigil .
# Use:    docker run --rm -it -v "$PWD":/work -e ANTHROPIC_API_KEY sigil run "your goal"
FROM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e

RUN apt-get update \
  && apt-get install -y --no-install-recommends git ca-certificates \
  && rm -rf /var/lib/apt/lists/*

# Claude Code is pinned by tools/claude-code/package-lock.json (integrity hashes), installed with npm ci.
COPY tools/claude-code/package.json tools/claude-code/package-lock.json /opt/claude-code/
RUN npm ci --prefix /opt/claude-code --omit=dev --no-audit --no-fund \
  && npm cache clean --force \
  && ln -s /opt/claude-code/node_modules/.bin/claude /usr/local/bin/claude

WORKDIR /opt/sigil
COPY package.json README.md LICENSE ./
COPY bin ./bin
COPY src ./src
COPY recipes ./recipes
COPY bench ./bench
COPY plugin ./plugin
# sigil has no runtime dependencies, so linking the entry point is the whole install.
RUN chmod +x /opt/sigil/bin/sigil.js && ln -s /opt/sigil/bin/sigil.js /usr/local/bin/sigil

USER node
RUN git config --global --add safe.directory '*'
WORKDIR /work
ENTRYPOINT ["sigil"]
CMD ["help"]
