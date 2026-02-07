FROM debian:bookworm-slim

# Install the "Headless Unity Stack"
RUN apt-get update && apt-get install -y \
    xvfb \
    libpulse0 \
    openbox \
    dbus \
    mesa-utils \
    libgl1-mesa-glx \
    libgl1-mesa-dri \
    libglu1-mesa \
    libxcursor1 \
    libxrandr2 \
    libxinerama1 \
    libxi6 \
    libxss1 \
    libxtst6 \
    libfontconfig1 \
    libxrender1 \
    alsa-utils \
    procps \
    menu \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

RUN echo 'pcm.!default { type plug slave.pcm "null" }' > /etc/asound.conf

# Generate a machine-id for DBus so Unity doesn't crash on Prefs
RUN mkdir -p /var/lib/dbus && \
    dbus-uuidgen > /var/lib/dbus/machine-id

WORKDIR /app

# Copy the entrypoint script into the container
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

RUN chmod -R 777 /app

CMD ["/app/entrypoint.sh"]
