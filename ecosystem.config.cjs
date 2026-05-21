module.exports = {
  apps: [
    {
      name: "snapvideohub",
      script: "server.js",
      instances: 1,
      exec_mode: "fork",
      max_memory_restart: "512M",
      env: {
        NODE_ENV: "production",
        HOST: "127.0.0.1",
        PORT: "3000",
        TRUST_PROXY: "true",
        YTDLP_PATH: "/usr/local/bin/yt-dlp",
        FFMPEG_PATH: "/usr/bin/ffmpeg",
        RATE_LIMIT_WINDOW_MS: "60000",
        API_RATE_LIMIT: "90",
        ANALYZE_RATE_LIMIT: "30",
        DOWNLOAD_RATE_LIMIT: "20",
        CONTACT_RATE_LIMIT: "5",
        RATE_LIMIT_BUCKETS: "5000",
        TOOL_CHECK_TIMEOUT_MS: "30000",
        MAX_EXTRACTOR_JOBS: "3",
        EXTRACTOR_QUEUE_SIZE: "20",
        EXTRACTOR_QUEUE_TIMEOUT_MS: "30000",
        EXTRACTOR_INFO_TIMEOUT_MS: "45000",
        EXTRACTOR_RETRIES: "1",
        EXTRACTOR_RETRY_DELAY_MS: "1500",
        DIRECT_FETCH_RETRIES: "1",
        DIRECT_FETCH_RETRY_DELAY_MS: "1000",
        YTDLP_RETRIES: "3",
        YTDLP_SOCKET_TIMEOUT_SEC: "20",
        PLATFORM_COOLDOWN_MS: "600000",
        YTDLP_AUTO_UPDATE: "false",
        YTDLP_UPDATE_INTERVAL_MS: "86400000",
        DIRECT_FETCH_USER_AGENT: "SnapVideoHub/1.0"
      }
    }
  ]
};
