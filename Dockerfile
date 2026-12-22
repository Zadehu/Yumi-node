FROM node:25-alpine

RUN apk add --no-cache git

WORKDIR /app

# Clone NodeLink v3.9.0 and apply ISRC-skip patch for JioSaavn/Gaana + Apple Music fallback
RUN git clone --branch v3.9.0 --depth 1 https://github.com/PerformanC/NodeLink.git .
COPY patch-isrc.mjs ./patch-isrc.mjs
RUN node patch-isrc.mjs && rm patch-isrc.mjs

# Install dependencies at build time (runtime auto-update is disabled in patch-isrc.mjs).
# Versions are fixed so a redeploy does not silently change the audio code:
# voice-opus 1.x is what NodeLink 3.9.0 asks for, voice is pinned to release 2.3.7.
RUN npm install --allow-git=all --ignore-scripts && \
    npm install @toddynnn/voice-opus@1.0.1 github:PerformanC/voice#2c3d0d27fd93cc63bc4e66bed1a1c00beed7cb5d --no-save --allow-git=all --ignore-scripts

# Copy custom configuration (YouTube & SoundCloud disabled; JioSaavn + Gaana + Spotify + Apple Music + Bandcamp + FloweryTTS)
COPY config.ts ./config.ts

EXPOSE 25582

ENV NODE_ENV=production \
    NODELINK_SERVER_HOST=0.0.0.0 \
    NODELINK_CLUSTER_ENABLED=false

CMD ["sh", "-c", "NODELINK_SERVER_PORT=${PORT:-25582} node --dns-result-order=ipv4first --experimental-strip-types src/index.ts"]
