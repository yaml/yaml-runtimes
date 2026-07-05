# syntax=docker/dockerfile:1
#
# Self-contained L4YAML runtime for the YAML matrix.
#
#   docker build -t yamlio/alpine-runtime-lean docker/lean
#   printf 'a: [1, 2]\n' | docker run -i --rm yamlio/alpine-runtime-lean l4yaml-event
#   printf 'a: [1, 2]\n' | docker run -i --rm yamlio/alpine-runtime-lean l4yaml-json
#
# L4YAML is a formally verified YAML 1.2.2 processor written in Lean 4
# (https://github.com/nasa-jpl/L4YAML). Its toolchain is glibc-based, so this
# image is Debian rather than Alpine and is not part of `alpine-runtime-all`.

# ---- build stage: compile the two testers from source -----------------------
FROM debian:bookworm AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
      curl git ca-certificates build-essential libgmp-dev \
  && rm -rf /var/lib/apt/lists/*
# elan installs the Lean version pinned by L4YAML's lean-toolchain on demand.
# (fetch-then-run, not `curl | sh`: a download failure must fail the build)
RUN curl -sSfL -o /tmp/elan-init.sh https://elan.lean-lang.org/elan-init.sh \
 && sh /tmp/elan-init.sh -y --default-toolchain none \
 && rm /tmp/elan-init.sh
ENV PATH="/root/.elan/bin:$PATH"

ARG L4YAML_REPO=https://github.com/nasa-jpl/L4YAML.git
ARG L4YAML_REF=v0.5.0
RUN git clone --depth 1 --branch "$L4YAML_REF" "$L4YAML_REPO" /src
WORKDIR /src
RUN lake build l4yaml-event l4yaml-json

# ---- runtime stage: glibc base + the Lean-static binaries -------------------
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends libgmp10 \
  && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/.lake/build/bin/l4yaml-event /opt/l4yaml/bin/l4yaml-event
COPY --from=build /src/.lake/build/bin/l4yaml-json  /opt/l4yaml/bin/l4yaml-json
COPY testers /yaml/bin
# /yaml/info/views.csv advertises the two views + L4YAML's version to the
# yaml-test-matrix runner (its gather_framework_info reads it; a missing file
# makes the runner treat the views as unsupported).
COPY info    /yaml/info/
RUN chmod +x /yaml/bin/* /opt/l4yaml/bin/*
ENV PATH="/yaml/bin:/opt/l4yaml/bin:$PATH"
ENV RUNTIME=lean
