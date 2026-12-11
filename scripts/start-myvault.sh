"================================"
echo " Starting MyVault"
echo "================================"

# 1. Start Tailscale Funnel in background
echo "[1/3] Starting Tailscale Funnel..."
tailscale funnel --bg 8080

# 2. Enter Alpine and launch everything
echo "[2/3] Starting Alpine services..."

alpine <<'ALPINE_SCRIPT'

echo "Starting Alpine SSH..."

mkdir -p /run

if [ -s /run/sshd-1331.pid ] && kill -0 "$(cat /run/sshd-1331.pid)" 2>/dev/null; then
    echo "SSHD already running"
else
    rm -f /run/sshd-1331.pid
    /usr/sbin/sshd -p 1331 -o PidFile=/run/sshd-1331.pid
fi

# Navigate to MyVault
cd /home/MyVault || exit 1

# Load environment variables
set -a
. ./.env
set +a

echo "Environment loaded"

# 3. Start frontend
echo "Starting Next.js frontend..."

cd /home/MyVault/frontend || exit 1

npm run start > /home/MyVault/frontend.log 2>&1 &

FRONTEND_PID=$!

# 4. Start Spring Boot backend using JAR
echo "Starting Spring Boot backend..."

cd /home/MyVault/backend || exit 1

JAR_FILE=$(find target -maxdepth 1 -name '*.jar' ! -name '*.original' | head -n 1)

if [ -z "$JAR_FILE" ]; then
    echo "ERROR: Backend JAR not found. Build it first."
    exit 1
fi

java -jar "$JAR_FILE" > /home/MyVault/backend.log 2>&1 &

BACKEND_PID=$!

echo "================================"
echo "MyVault services launched"
echo "Frontend PID: $FRONTEND_PID"
echo "Backend PID: $BACKEND_PID"
echo "================================"

# Keep PRoot alive while applications run
wait

ALPINE_SCRIPT

echo "MyVault Alpine environment exited."
```