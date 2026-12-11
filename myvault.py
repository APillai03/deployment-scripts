import subprocess
import os
import sys
import time

SCRIPT = "./scripts/start-myvault.sh"

print("================================")
print(" Starting MyVault Deployment")
print("================================")

print("Current working directory:", os.getcwd())


if not os.path.exists(SCRIPT):
    print("ERROR: Startup script not found")
    sys.exit(1)

# Launch the startup script
process = subprocess.Popen(
    ["/bin/sh", SCRIPT],
    stdout=sys.stdout,
    stderr=sys.stderr,
    start_new_session=True
)

print(f"MyVault deployment started. PID: {process.pid}")

# Keep deployment process alive
try:
    while True:
        status = process.poll()

        if status is not None:
            print(f"Deployment exited with code: {status}")
            sys.exit(status)

        time.sleep(5)

except KeyboardInterrupt:
    print("Deployment launcher interrupted.")
