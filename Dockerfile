FROM alpine:3.22

ARG ZIG_VERSION=0.16.0
ARG TARGETARCH

RUN apk add --no-cache curl xz \
 && case "$TARGETARCH" in \
      arm64) ZIG_ARCH=aarch64 ;; \
      amd64) ZIG_ARCH=x86_64 ;; \
      *) echo "unsupported arch: $TARGETARCH" && exit 1 ;; \
    esac \
 && curl -fsSL "https://ziglang.org/download/${ZIG_VERSION}/zig-${ZIG_ARCH}-linux-${ZIG_VERSION}.tar.xz" \
    | tar -xJ -C /opt \
 && mv /opt/zig-${ZIG_ARCH}-linux-${ZIG_VERSION} /opt/zig \
 && ln -s /opt/zig/zig /usr/local/bin/zig \
 && apk del curl xz

# iproute2 provides `ip tuntap`, used by run.sh to create the TUN device.
# tcpdump is for watching traffic on tun0 while debugging the stack.
RUN apk add --no-cache iproute2 tcpdump

CMD ["/bin/sh"]
