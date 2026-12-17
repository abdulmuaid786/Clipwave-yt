# Clipwave

Paste one permitted YouTube link, choose a quality and select **Download MP4**. The browser saves the file after processing. **Save again** retries the save without processing the video again while the file is still available.

For a Windows x64 PC, extract the whole ZIP and double-click **Start-Clipwave.cmd**. See [START-HERE.txt](START-HERE.txt) for first use. Opening an HTML file directly cannot start the server.

## Get an online address without editing the code

This package includes a Docker web service and a [Render Blueprint](https://render.com/docs/blueprint-spec). No address has been published. The hosting account and the network used to contact YouTube affect availability.

1. In GitHub, create a private repository. Choose **Add file → Upload files**. Drag in the contents of the extracted folder, including the subfolders, and commit. Make sure Dockerfile and render.yaml appear at the top level.
2. In the [Render dashboard](https://dashboard.render.com/), choose **New → Blueprint** and connect that repository.
3. Enter a strong, unique password for **SITE_PASSWORD**. Review the service plan, usage limits and any costs before deploying. The included configuration requests the free plan. A small instance may be slow or run out of memory on long conversions.
4. When the service is ready, open its HTTPS address. Sign in with the username **clipwave** and the password you chose. This password belongs only to your website. Keep it private.

The [Docker web service](https://render.com/docs/docker) builds the app and handles both the page and the API. The app needs a running server with outbound internet access, FFmpeg and temporary disk space. Static Netlify hosting of the dist folder alone cannot process a link.

If YouTube requests sign-in or verification from a hosting provider, the server cannot retrieve that video. The **Windows launcher** runs the service on your computer using your own network. Availability still depends on YouTube. Clipwave does not accept account cookies, unlock private or paid content, or bypass restrictions. Use only material you have permission to download under the [YouTube terms](https://www.youtube.com/static?template=terms) and applicable rights.

## What is included

| Format | Output |
| --- | --- |
| MP4 | H.264 video and AAC audio |
| WebM | VP9 video and Opus audio |
| MP3 | 128 or 192 kbps |
| M4A | AAC at 128 or 192 kbps |

The picker offers 480p at up to 30 fps and 720p or 1080p at up to 60 fps. It shows 1080p60 HD only when a matching source is available. Lower tiers can be made by reducing the size of a higher-quality video. Smaller source videos may have a native option below 480p. Video downloads include audio. Portrait orientation is preserved. Available formats can differ for each link.

**Convert a local file** uses the browser for short videos or audio up to 150 MiB and five minutes. It never uploads that file. Supported codecs depend on the device. Use a current Chrome or Edge browser. The browser stores the theme and up to 20 recent download records. Clear the list in History.

## Deployment options

| Mode | How jobs are stored | Default limits for link downloads |
| --- | --- | --- |
| Windows launcher | Temporary records in memory | 2 hours, 2 GiB per file |
| Docker Compose | MongoDB on a private container network | 1 hour, 1 GiB per file |
| Single Docker service | Temporary records in memory, or MongoDB when configured | 1 hour, 1 GiB per file |
| Render Blueprint | Temporary records in memory | 1 hour, 512 MiB per file |

One application instance owns its job queue and working directory. A single Docker service runs without a database account. For MongoDB, set the optional MONGODB_URI secret to a connection string with a dedicated database name. Keep a single app instance per database and working directory. Docker Compose starts the full MongoDB, Express, React and Node.js stack automatically.

For local Docker use, run the following in the extracted folder with Docker and Compose installed.

```sh
docker compose up -d --build --wait
```

Open [Clipwave](http://127.0.0.1:3000). To stop it, run `docker compose stop`. A separate Docker host should forward HTTPS requests to the application port. Configure SITE_PASSWORD for private access before exposing a service online. Set resource and bandwidth limits on the host. Keep the database private. The API and frontend use one origin.

Ready files expire after 15 minutes by default, or 10 minutes in the Render configuration. Jobs and inspections use random identifiers. Treat job URLs as private. The server checks expired files every 30 seconds while running and when restarting. Memory-backed jobs disappear on restart. Temporary files can remain on disk while the service is stopped. On Windows the tools and temporary folders are in %LOCALAPPDATA%\\Clipwave. After stopping the app you can delete that directory to remove them. Browser downloads are separate.

## Checks performed for this release

All 13 automated tests passed on Linux with Node.js 24, MongoDB 7, yt-dlp 2026.12.12 and FFmpeg 7. The controlled integration test presented separate video and audio tracks through a local manifest. The real extractor fetched them, the worker merged and converted them, and the test downloaded and decoded each output.

| MP4 | Measured dimensions | Frames per second | Audio |
| --- | --- | --- | --- |
| 480p | 854 × 480 | 30 | AAC |
| 720p HD | 1280 × 720 | 60 | AAC |
| 1080p60 HD | 1920 × 1080 | approximately 60 | AAC |

Chromium checks covered paste, manual entry, quality selection, file saving, history, themes and local audio conversion on desktop and phone-sized layouts. Test clips are isolated under tests/fixtures and are never returned for a real link. The installed Windows tool downloads and hashes were checked from Linux. The native Windows launch and a running Docker container were not exercised. Docker Compose configuration was validated.

**Live YouTube verification remains incomplete.** YouTube requested sign-in from the test network. A live download from YouTube was not confirmed. The server reports this condition in the interface.

## Maintenance

The built React site is under dist. The bundled desktop server and tool installer are under runtime. Source code is under src, shared, server and scripts. Browser library notices are in public/credits.txt and bundled server notices are in runtime/third-party-notices.txt. First use downloads official [Node.js](https://nodejs.org/dist/v24.24.0/), [yt-dlp](https://github.com/yt-dlp/yt-dlp/releases/tag/2026.12.12) and the [Gyan FFmpeg Windows build](https://github.com/GyanD/codexffmpeg/releases/tag/9.1). The launcher verifies SHA-256 checksums and uses the cached tools on later launches. YouTube changes can require an updated extractor.

For a source build use Node 24, FFmpeg, ffprobe and a Python environment with the packages in requirements.txt. Run npm ci, npm run build and npm start from the project root. The portable desktop bundles can be regenerated with npm run portable. The production API is enabled in every build. The optional Vite development server proxies API requests to the local server on port 3000.

The server accepts PORT, BIND_ADDRESS, MONGODB_URI, SITE_PASSWORD, DOWNLOAD_DIR, MAX_FILE_MB, MAX_DURATION_SECONDS, JOB_TIMEOUT_SECONDS, FILE_TTL_MINUTES, QUEUE_LIMIT, WORKERS and TRUST_PROXY_HOPS. Set the proxy hop count only for a verified proxy setup. The public health endpoint is GET /api/health.

For the full test suite on Linux use a development MongoDB instance that permits creating and dropping the randomly named test databases. The extractor tests use local files.

```sh
TEST_EXTRACTOR=1 TEST_MONGODB_URI=mongodb://127.0.0.1:27017 npm test
```
