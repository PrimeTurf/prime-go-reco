FROM python:3.11-slim

# ffmpeg is required both for the /reco transcode step and by shazamio.
RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# yt-dlp has needed a JavaScript engine to read YouTube since late 2025, and
# deno is the one it looks for by default. Without it YouTube songs do not
# resolve at all. This copies the single deno binary from its official image.
COPY --from=denoland/deno:bin /deno /usr/local/bin/deno

WORKDIR /app

# Install Python deps first for better layer caching.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

# Render provides $PORT; default to 8000 for local runs.
ENV PORT=8000
EXPOSE 8000

CMD ["sh", "-c", "uvicorn app:app --host 0.0.0.0 --port ${PORT:-8000}"]
