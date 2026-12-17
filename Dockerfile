FROM node:24-trixie-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-fund --no-audit
COPY public ./public
COPY index.html vite.config.js ./
COPY src ./src
COPY shared ./shared
RUN npm run build && npm prune --omit=dev --no-audit --no-fund

FROM node:24-trixie-slim
ENV NODE_ENV=production PORT=3000 BIND_ADDRESS=0.0.0.0 PATH=/opt/media/bin:$PATH \
    DOWNLOAD_DIR=/var/lib/clipwave PYTHONDONTWRITEBYTECODE=1
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates python3 python3-venv ffmpeg \
    && rm -rf /var/lib/apt/lists/* \
    && python3 -m venv /opt/media \
    && install -d -m 0700 -o node -g node /var/lib/clipwave
COPY requirements.txt /opt/media/requirements.txt
RUN /opt/media/bin/pip install --no-cache-dir -r /opt/media/requirements.txt \
    && yt-dlp --version && ffmpeg -version && ffprobe -version \
    && /opt/media/bin/python -c "import yt_dlp_ejs"
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY package.json ./
COPY shared ./shared
COPY server ./server
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=8s --start-period=25s --retries=3 CMD ["node","-e","fetch('http://127.0.0.1:'+process.env.PORT+'/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"]
CMD ["node","server/start.js"]
