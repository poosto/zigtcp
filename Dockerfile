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

RUN apk add --no-cache iproute2 tcpdump
RUN apk add --no-cache mandoc mandoc-apropos man-pages less \
      iproute2-doc tcpdump-doc less-doc

ENV PAGER=less

CMD ["/bin/sh"]
