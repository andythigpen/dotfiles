FROM node:24-bookworm-slim AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        python3 \
    && npm install -g --prefix /opt/agent --ignore-scripts @earendil-works/pi-coding-agent \
    && npm install -g --prefix /opt/agent @jmfederico/pi-web --allow-scripts=node-pty \
    && npm cache clean --force \
    && rm -rf /opt/agent/lib/node_modules/@jmfederico/pi-web/node_modules/node-pty/prebuilds \
    && rm -rf /var/lib/apt/lists/*

FROM node:24-bookworm-slim

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        coreutils \
        curl \
        git \
        jq \
        openssh-client \
        python3 \
        python3-yaml \
        ripgrep \
        sudo \
        tar \
    && case "$(dpkg --print-architecture)" in \
        amd64) yq_arch=amd64 ;; \
        arm64) yq_arch=arm64 ;; \
        *) echo "Unsupported architecture: $(dpkg --print-architecture)" >&2; exit 1 ;; \
    esac \
    && curl -fsSL "https://github.com/mikefarah/yq/releases/latest/download/yq_linux_${yq_arch}" \
        -o /usr/local/bin/yq \
    && chmod +x /usr/local/bin/yq \
    && curl -fsSL https://mise.run | MISE_INSTALL_PATH=/usr/local/bin/mise sh \
    && printf '%s\n' 'node ALL=(ALL:ALL) NOPASSWD:ALL' > /etc/sudoers.d/010_node-nopasswd \
    && chmod 0440 /etc/sudoers.d/010_node-nopasswd \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/agent /opt/agent
COPY start-pi-web.sh /usr/local/bin/start-pi-web

# Bundled theme-only PI WEB plugin; linked into $PI_WEB_DATA_DIR/plugins at boot
# by start-pi-web (see start-pi-web.sh).
COPY pi-web-theme-catppuccin /opt/pi-web-plugins/catppuccin

USER 1000:1000

ENV PATH="/opt/agent/bin:${PATH}"
ENV PI_WEB_HOST=0.0.0.0
ENV PI_WEB_PORT=8504
# Make Catppuccin Mocha the gateway default theme (auto off: dark-only theme).
ENV PI_WEB_DEFAULT_THEME='{"themeId":"catppuccin:catppuccin-mocha","auto":false}'
EXPOSE 8504

# Run both PI WEB processes directly; containers do not use user services.
CMD ["/usr/local/bin/start-pi-web"]
