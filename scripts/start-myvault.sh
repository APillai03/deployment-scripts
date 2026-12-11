
#!/bin/sh

echo "================================"
echo " Starting MyVault"
echo "================================"

# 1. Start SSH
echo "[1/3] Starting Alpine SSH..."

mkdir -p /run

if [ -s /run/sshd-1331.pid ] && kill -0 "$(cat /run/sshd-1331.pid)" 2>/dev/null; then
    echo "SSHD already running"
else
    rm -f /run/sshd-1331.pid
    /usr/sbin/sshd -p 1331 -o PidFile=/run/sshd-1331.pid
fi

# 2. Load environment
cd ../../home/MyVault || exit 1

set -a
. ./.env
set +a

echo "Environment loaded"

# 3. Start frontend
echo "Starting Next.js frontend..."

cd ../../home/MyVault/frontend || exit 1

npm run start > ../../home/MyVault/frontend.log 2>&1 &
FRONTEND_PID=$!

# 4. Start backend
echo "Starting Spring Boot backend..."

cd ../../home/MyVault/backend || exit 1

JAR_FILE=$(find target -maxdepth 1 -name '*.jar' ! -name '*.original' | head -n 1)

if [ -z "$JAR_FILE" ]; then
    echo "ERROR: Backend JAR not found."
    exit 1
fi

java -jar "$JAR_FILE" > ../../home/MyVault/backend.log 2>&1 &
BACKEND_PID=$!

echo "================================"
echo "MyVault services launched"
echo "Frontend PID: $FRONTEND_PID"
echo "Backend PID: $BACKEND_PID"
echo "================================"

wait
