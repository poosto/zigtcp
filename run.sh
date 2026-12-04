#!/bin/sh
# Usage: ./run.sh <image>
#
# Starts the dev container and, inside it, creates a TUN device for the stack:
#   tun0 = 10.0.0.1/24  (the kernel's side of the link)
# The stack itself should answer as another address in the subnet, e.g. 10.0.0.2.
#
# Your program attaches to the existing device by opening /dev/net/tun and
# issuing TUNSETIFF with the name in $TUN_DEV.
#
# The container gets a fixed name ($CONTAINER_NAME), so only one can run at a
# time. To open another shell in the SAME container (same network namespace,
# same tun0), run from the host:
#   docker exec -it zigtcp sh
set -e

IMAGE="${1:?usage: ./run.sh <image>}"
CONTAINER_NAME="zigtcp"
TUN_DEV="tun0"
TUN_ADDR="10.0.0.1/24"
APP_DIR="zigtcp"

docker run -it --rm \
  --name "$CONTAINER_NAME" \
  --cap-add=NET_ADMIN \
  --device /dev/net/tun \
  -v "$(pwd):/$APP_DIR" \
  -v /$APP_DIR/build \
  -e TUN_DEV="$TUN_DEV" \
  -e TUN_ADDR="$TUN_ADDR" \
  "$IMAGE" \
  sh -c '
    set -e
    ip tuntap add dev "$TUN_DEV" mode tun
    ip addr add "$TUN_ADDR" dev "$TUN_DEV"
    ip link set "$TUN_DEV" up
    echo "[run.sh] $TUN_DEV up at $TUN_ADDR"
    exec /bin/sh
  '
