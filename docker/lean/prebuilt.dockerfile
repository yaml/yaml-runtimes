# syntax=docker/dockerfile:1
#
# Prebuilt L4YAML runtime for the YAML matrix.
#
# Packages already-compiled `l4yaml-event` / `l4yaml-json` (Lean-static binaries)
# into a glibc runtime image WITHOUT recompiling in Docker. This is the path
# L4YAML's own CI uses: it builds the testers natively for the commit under test,
# then drops them in here, so the matrix scores exactly that commit rather than
# the released tarball cloned by docker/lean/Dockerfile.
#
# Stage the binaries into the build context first, then build with context
# `docker/lean`:
#
#   install -D .lake/build/bin/l4yaml-event docker/lean/prebuilt/l4yaml-event
#   install -D .lake/build/bin/l4yaml-json  docker/lean/prebuilt/l4yaml-json
#   docker build -t yamlio/alpine-runtime-lean -f docker/lean/prebuilt.dockerfile docker/lean
#
# The binaries statically link the Lean runtime, so the image needs only libgmp10.
# A binary compiled on an older glibc (e.g. an EL9 CI runner, glibc 2.34) runs on
# bookworm's newer glibc by forward compatibility.
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends libgmp10 \
  && rm -rf /var/lib/apt/lists/*

COPY prebuilt/l4yaml-event /opt/l4yaml/bin/l4yaml-event
COPY prebuilt/l4yaml-json  /opt/l4yaml/bin/l4yaml-json
COPY testers               /yaml/bin/
COPY info                  /yaml/info/

RUN chmod +x /yaml/bin/* /opt/l4yaml/bin/*

ENV PATH="/yaml/bin:/opt/l4yaml/bin:$PATH"
ENV RUNTIME=lean
