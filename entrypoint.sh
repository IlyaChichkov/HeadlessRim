#!/bin/bash
set -e

echo "--- SETUP: CLEANING ENVIRONMENT ---"
rm -f /tmp/.X99-lock
rm -f /app/game/rimworld_log.txt  # Delete old log

# Fake Audio & Steam (Prevents hangs)
echo "294100" > /app/game/steam_appid.txt
export SDL_AUDIODRIVER=dummy
export AUDIODEV=null
export PULSE_SERVER=

# Start Display (Manual Xvfb is more reliable than xvfb-run)
echo "--- SETUP: STARTING VIRTUAL MONITOR ---"
Xvfb :99 -screen 0 1280x720x24 &
X_PID=$!
export DISPLAY=:99

# WAITING LOOP: Wait until the X11 socket appears
echo "--- WAITING FOR Xvfb TO INITIALIZE ---"
for i in {1..30}; do
  if [ -S /tmp/.X11-unix/X99 ]; then
    echo "Xvfb is ready."
    break
  fi
  echo "Waiting for Xvfb... ($i/30)"
  sleep 0.5
done

# Double check if Xvfb actually stayed alive
if ! kill -0 $X_PID 2>/dev/null; then
  echo "CRITICAL ERROR: Xvfb failed to start or crashed."
  exit 1
fi

# ---------------------------------------------------------
# DBUS FIX (Common Unity Crash Source)
# ---------------------------------------------------------
# Unity sometimes crashes on minimal Linux if /var/lib/dbus/machine-id is missing
if [ ! -f /var/lib/dbus/machine-id ]; then
    echo "Generating DBus machine ID..."
    mkdir -p /var/lib/dbus
    dbus-uuidgen > /var/lib/dbus/machine-id
fi

echo "--- LAUNCHING RIMWORLD ---"
./game/RimWorldLinux \
  -batchmode \
  -nographics \
  -noshaders \
  -force-opengl \
  -startServer \
  -logFile /app/game/rimworld_log.txt \
  -startServer &

# Tail the log immediately (This keeps the container alive)
echo "--- TAILING LOG FILE ---"
sleep 1
tail -f /app/game/rimworld_log.txt
