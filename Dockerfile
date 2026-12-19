# Game Archiver image. GitHub builds and publishes it automatically on every update:
#   ghcr.io/seanwithanai/game-archiver:latest
# You don't need to build it yourself. See docker-compose.yml or truenas-app.yaml.
FROM python:3.13-alpine

LABEL org.opencontainers.image.title="Game Archiver" \
      org.opencontainers.image.description="Downloads your GOG library into clean 7z files and keeps your emulators up to date" \
      org.opencontainers.image.source="https://github.com/SeanwithanAI/Game-Archiver" \
      org.opencontainers.image.licenses="NOASSERTION"

# 7-Zip makes the archives; tzdata lets TZ pick the right hour for the daily sync.
RUN apk add --no-cache 7zip tzdata

WORKDIR /app
COPY game_archiver.py ./

# 568 is the TrueNAS "apps" user. Owning the empty folders means plain Docker
# named volumes start out writable with no extra setup.
RUN mkdir -p /config /staging /archive && chown 568:568 /config /staging /archive

ENV GOGA_CONFIG=/config GOGA_STAGING=/staging GOGA_ARCHIVE=/archive GOGA_PORT=8765 PYTHONDONTWRITEBYTECODE=1
# No VOLUME line on purpose: if a folder isn't mapped in the YAML, the app detects it and pauses
# instead of quietly filling a hidden Docker volume.
EXPOSE 8765
USER 568:568

HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8765/healthz')"

CMD ["python", "-u", "/app/game_archiver.py"]
