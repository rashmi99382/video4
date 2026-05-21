# SnapVideoHub AWS EC2 Deployment

SnapVideoHub needs the Node backend in `server.js`, plus `yt-dlp` for public platform extraction. `ffmpeg` is needed for merged HD streams and audio handling. Direct public media URLs can work without `yt-dlp`.

## 1. EC2 Setup

Use Ubuntu 22.04 or 24.04 on EC2. In the AWS security group, open only:

```text
22/tcp   your IP only
80/tcp   public
443/tcp  public
```

Do not expose the Node port publicly. The PM2 config binds Node to `127.0.0.1:3000`, and Nginx proxies public traffic to it.

## 2. Install Packages

SSH into the instance:

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg nginx python3 ffmpeg
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
```

Install `yt-dlp`:

```bash
sudo curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o /usr/local/bin/yt-dlp
sudo chmod a+rx /usr/local/bin/yt-dlp
```

Verify:

```bash
node --version
npm --version
/usr/local/bin/yt-dlp --version
ffmpeg -version
```

## 3. Upload And Check The App

From the project directory on EC2:

```bash
npm install --omit=dev --no-audit --no-fund
npm run check
```

For a quick direct test:

```bash
HOST=127.0.0.1 PORT=3000 YTDLP_PATH=/usr/local/bin/yt-dlp FFMPEG_PATH=/usr/bin/ffmpeg npm start
```

Then in another SSH session:

```bash
curl http://127.0.0.1:3000/api/health
```

## 4. Run With PM2

This repo includes `ecosystem.config.cjs` for EC2 production settings:

```bash
sudo npm install -g pm2
pm2 start ecosystem.config.cjs
pm2 save
pm2 startup
```

Run the command printed by `pm2 startup`, then check:

```bash
pm2 status
pm2 logs snapvideohub
curl http://127.0.0.1:3000/api/health
```

After code changes:

```bash
npm run check
pm2 restart snapvideohub --update-env
```

## 5. Nginx Reverse Proxy

Create `/etc/nginx/sites-available/snapvideohub`:

```nginx
server {
    listen 80;
    server_name snapvideohub.com www.snapvideohub.com;

    client_max_body_size 1m;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_buffering off;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
    }
}
```

Enable it:

```bash
sudo ln -s /etc/nginx/sites-available/snapvideohub /etc/nginx/sites-enabled/snapvideohub
sudo nginx -t
sudo systemctl reload nginx
```

## 6. SSL

Point your domain DNS `A` records to the EC2 public IPv4 address, then install Certbot:

```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d snapvideohub.com -d www.snapvideohub.com
```

Test:

```bash
curl https://snapvideohub.com/api/health
```

The health output should include `ytDlp: true`, `ffmpeg: true`, and the active request limits.

## 7. Production Settings

The important environment variables are already in `ecosystem.config.cjs`:

```text
HOST=127.0.0.1
PORT=3000
TRUST_PROXY=true
YTDLP_PATH=/usr/local/bin/yt-dlp
FFMPEG_PATH=/usr/bin/ffmpeg
RATE_LIMIT_WINDOW_MS=60000
ANALYZE_RATE_LIMIT=30
DOWNLOAD_RATE_LIMIT=20
CONTACT_RATE_LIMIT=5
RATE_LIMIT_BUCKETS=5000
TOOL_CHECK_TIMEOUT_MS=30000
MAX_EXTRACTOR_JOBS=3
EXTRACTOR_QUEUE_SIZE=20
EXTRACTOR_QUEUE_TIMEOUT_MS=30000
EXTRACTOR_INFO_TIMEOUT_MS=45000
EXTRACTOR_RETRIES=1
EXTRACTOR_RETRY_DELAY_MS=1500
DIRECT_FETCH_RETRIES=1
DIRECT_FETCH_RETRY_DELAY_MS=1000
YTDLP_RETRIES=3
YTDLP_SOCKET_TIMEOUT_SEC=20
PLATFORM_COOLDOWN_MS=600000
YTDLP_AUTO_UPDATE=false
YTDLP_UPDATE_INTERVAL_MS=86400000
DIRECT_FETCH_USER_AGENT=SnapVideoHub/1.0
```

Increase limits only after watching CPU, memory, bandwidth, and PM2 logs.

## 8. Platform Limits

Cloud hosts, including AWS EC2, can be challenged by YouTube, Instagram, TikTok, Reddit, and other platforms. If a platform returns bot, captcha, login, private, region, DRM, or account checks, that is a source-platform access limit rather than a Node deployment failure.

Keep the service limited to public media you are allowed to download. Do not put personal social-platform cookies into a public downloader. For account-required access, use official APIs or a private, user-authorized product flow that follows the source platform terms.

The backend now uses request rate limits, an extractor queue, transient retries, platform cooldowns, and clearer error messages so repeated blocked requests do not overload the server.

Proxy fallback is not enabled as a public anti-bot bypass. If your organization needs an outbound proxy for normal network routing, configure it outside this app at the server/network layer and make sure it follows the source platform terms.

Keep `yt-dlp` updated manually:

```bash
sudo /usr/local/bin/yt-dlp -U
pm2 restart snapvideohub --update-env
```

You can also enable guarded automatic updates by setting `YTDLP_AUTO_UPDATE=true`; it runs at most once per `YTDLP_UPDATE_INTERVAL_MS`.

Teacher note:

```text
Cloud IPs are sometimes challenged by YouTube anti-bot systems, so we implemented server-side optimization and request control mechanisms.
```
