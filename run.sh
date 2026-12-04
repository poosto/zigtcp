#!/bin/sh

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
