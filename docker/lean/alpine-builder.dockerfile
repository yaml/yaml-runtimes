# L4YAML builder image.
#
# NOTE ON BASE IMAGE: unlike the other yaml-runtimes builders this is *not*
# Alpine-based. Lean 4's official toolchain links against glibc, so L4YAML is
# built and run on Debian. The `lean` runtime is therefore standalone and is not
# folded into the aggregate `alpine-runtime-all` image.
FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
      curl \
      git \
      ca-certificates \
      build-essential \
      libgmp-dev \
      wget \
  && rm -rf /var/lib/apt/lists/*

# elan: the Lean version manager. It installs the toolchain pinned by each
# project's lean-toolchain file on demand, so no Lean version is baked in here.
# (fetch-then-run, not `curl | sh`: a download failure must fail the build)
# ELAN_HOME is /opt/elan and world-writable because build.pl runs the build
# script as the invoking (non-root) uid; the toolchain download at build time
# must be able to land there.
ENV ELAN_HOME=/opt/elan
RUN curl -sSfL -o /tmp/elan-init.sh https://elan.lean-lang.org/elan-init.sh \
 && sh /tmp/elan-init.sh -y --default-toolchain none --no-modify-path \
 && rm /tmp/elan-init.sh \
 && chmod -R a+rwX /opt/elan
ENV PATH="/opt/elan/bin:$PATH"
