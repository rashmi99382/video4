FROM node:20-bookworm-slim

ENV NODE_ENV=production
ENV PORT=3000
ENV HOST=0.0.0.0
ENV YTDLP_PATH=/usr/local/bin/yt-dlp
ENV FFMPEG_PATH=/usr/bin/ffmpeg
ENV RATE_LIMIT_WINDOW_MS=60000
ENV API_RATE_LIMIT=90
ENV ANALYZE_RATE_LIMIT=30
ENV DOWNLOAD_RATE_LIMIT=20
ENV CONTACT_RATE_LIMIT=5
ENV RATE_LIMIT_BUCKETS=5000
ENV TOOL_CHECK_TIMEOUT_MS=30000
ENV MAX_EXTRACTOR_JOBS=3
ENV EXTRACTOR_QUEUE_SIZE=20
ENV EXTRACTOR_QUEUE_TIMEOUT_MS=30000
ENV EXTRACTOR_INFO_TIMEOUT_MS=45000
ENV EXTRACTOR_RETRIES=1
ENV EXTRACTOR_RETRY_DELAY_MS=1500
ENV DIRECT_FETCH_RETRIES=1
ENV DIRECT_FETCH_RETRY_DELAY_MS=1000
ENV YTDLP_RETRIES=3
ENV YTDLP_SOCKET_TIMEOUT_SEC=20
ENV PLATFORM_COOLDOWN_MS=600000
ENV YTDLP_AUTO_UPDATE=false
ENV YTDLP_UPDATE_INTERVAL_MS=86400000
ENV DIRECT_FETCH_USER_AGENT=SnapVideoHub/1.0

WORKDIR /app

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    ffmpeg \
    python3 \
  && rm -rf /var/lib/apt/lists/*

RUN curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o /usr/local/bin/yt-dlp \
  && chmod a+rx /usr/local/bin/yt-dlp \
  && /usr/local/bin/yt-dlp --version \
  && ffmpeg -version

COPY package*.json ./
RUN npm install --omit=dev --no-audit --no-fund

COPY . .

EXPOSE 3000

CMD ["npm", "start"]
