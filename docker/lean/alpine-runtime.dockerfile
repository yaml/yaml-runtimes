# L4YAML runtime image.
#
# NOTE ON BASE IMAGE: glibc (Debian) rather than Alpine — see alpine-builder.dockerfile.
# The compiled testers statically link the Lean runtime, so the runtime image
# needs only a base C library.
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
      libgmp10 \
  && rm -rf /var/lib/apt/lists/*

# /build (== var/build/lean) carries /opt/l4yaml/bin/{l4yaml-event,l4yaml-json}
COPY var/build/lean /
COPY docker/lean/testers /yaml/bin/
# /yaml/info/views.csv advertises the two views + version to the matrix runner
# (yaml-test-matrix's gather_framework_info reads it via `cat /yaml/info/views.csv`).
COPY docker/lean/info /yaml/info/

RUN chmod +x /yaml/bin/*

ENV PATH="/yaml/bin:/opt/l4yaml/bin:$PATH"

ENV RUNTIME=lean
