ARG BUILD_FROM=ghcr.io/home-assistant/aarch64-base:3.24
# The official Gatus image, for its binary. It is built FROM scratch, so the
# binary is static and runs on the Alpine base below
FROM ghcr.io/twin/gatus:v5.38.0 AS gatus
# oauth2-proxy, for OIDC sign-in on the status page's own port. Also a static
# binary, from a distroless image
FROM quay.io/oauth2-proxy/oauth2-proxy:v7.15.6 AS oauth2-proxy

# hadolint ignore=DL3006
FROM ${BUILD_FROM}

# Set Shell
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Setup Base
ARG BUILD_ARCH=aarch64

# nginx serves Gatus under the Home Assistant Ingress path, which Gatus can't
# do by itself
RUN \
    apk add --no-cache \
        nginx=1.30.8-r1 \
    \
    && rm -f /etc/nginx/http.d/default.conf

# Copy Gatus and oauth2-proxy
COPY --from=gatus /gatus /usr/bin/gatus
COPY --from=oauth2-proxy /bin/oauth2-proxy /usr/bin/oauth2-proxy

# Copy Root Filesystem
COPY rootfs /

# Ensure correct permissions
RUN \
    chmod a+x \
        /etc/s6-overlay/s6-rc.d/gatus/run \
        /etc/s6-overlay/s6-rc.d/gatus/finish \
        /etc/s6-overlay/s6-rc.d/nginx/run \
        /etc/s6-overlay/s6-rc.d/nginx/finish \
        /etc/s6-overlay/s6-rc.d/oauth2-proxy/run \
        /etc/s6-overlay/s6-rc.d/oauth2-proxy/finish \
        /usr/bin/gatus-ingress-patch

# Build arguments
ARG BUILD_ARCH
ARG BUILD_DATE
ARG BUILD_DESCRIPTION
ARG BUILD_NAME
ARG BUILD_REF
ARG BUILD_REPOSITORY
ARG BUILD_VERSION

# Labels
LABEL \
    io.hass.name="${BUILD_NAME}" \
    io.hass.description="${BUILD_DESCRIPTION}" \
    io.hass.arch="${BUILD_ARCH}" \
    io.hass.type="addon" \
    io.hass.version=${BUILD_VERSION} \
    maintainer="MrEditor97 <dev@mreditor97.co.uk>" \
    org.opencontainers.image.title="${BUILD_NAME}" \
    org.opencontainers.image.description="${BUILD_DESCRIPTION}" \
    org.opencontainers.image.vendor="Home Assistant Apps" \
    org.opencontainers.image.authors="MrEditor97 <dev@mreditor97.co.uk>" \
    org.opencontainers.image.licenses="MIT" \
    org.opencontainers.image.url="https://github.com/mreditor97/homeassistant-apps" \
    org.opencontainers.image.source="https://github.com/${BUILD_REPOSITORY}" \
    org.opencontainers.image.documentation="https://github.com/${BUILD_REPOSITORY}/blob/master/README.md" \
    org.opencontainers.image.created=${BUILD_DATE} \
    org.opencontainers.image.revision=${BUILD_REF} \
    org.opencontainers.image.version=${BUILD_VERSION}
