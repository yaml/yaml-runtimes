# L4YAML runtime

[L4YAML](https://github.com/nasa-jpl/L4YAML) is a **formally verified** YAML
1.2.2 processor written in [Lean 4](https://lean-lang.org). This runtime exposes
two testers for the [YAML matrix](https://matrix.yaml.info):

| tester         | reads (stdin) | writes (stdout)                         |
| -------------- | ------------- | --------------------------------------- |
| `l4yaml-event` | YAML stream   | yaml-test-suite event notation          |
| `l4yaml-json`  | YAML stream   | Core-Schema JSON (one document per line) |

Both exit non-zero on a scan/parse error.

## Why this runtime is not Alpine-based

Every other runtime in yaml-runtimes is Alpine (musl). Lean 4's official
toolchain links against **glibc**, so the L4YAML builder and runtime images are
Debian instead. Consequently `lean` is a **standalone** runtime — it is not
copied into the aggregate `alpine-runtime-all` image. Run it directly:

```bash
docker build -t yamlio/alpine-runtime-lean docker/lean
printf 'a: [1, 2]\n' | docker run -i --rm yamlio/alpine-runtime-lean l4yaml-event
printf 'a: [1, 2]\n' | docker run -i --rm yamlio/alpine-runtime-lean l4yaml-json
```

The compiled testers **statically link the Lean runtime**, so the runtime image
needs only a base C library (`libgmp10`), keeping it small apart from the two
binaries.

## Two build paths

* **From source** (`docker/lean/Dockerfile`, and the build.pl-integrated
  `alpine-builder.dockerfile` + `utils/lean-l4yaml-build.sh`): clones
  `nasa-jpl/L4YAML` and runs `lake build l4yaml-event l4yaml-json`. This
  compiles the verified library and takes several minutes.

  > The `l4yaml-event` / `l4yaml-json` lake targets are on `main` (the default
  > ref). Override the repo/ref with `--build-arg L4YAML_REPO=...
  > --build-arg L4YAML_REF=...`.

* **Prebuilt**: because the binaries are Lean-static, an existing
  `.lake/build/bin/l4yaml-event` / `l4yaml-json` can be dropped straight into a
  `debian:bookworm-slim` image under `/opt/l4yaml/bin` with the testers in
  `/yaml/bin`. This is the quickest way to package a local build.

## How L4YAML scores

Scored over the yaml-test-suite *data* form the way the matrix does (event match
vs `test.event`, JSON match vs `in.json`, error tests must be rejected):

| axis  | correct | notes                                                       |
| ----- | ------- | ----------------------------------------------------------- |
| event | 402/402 | all 308 valid event streams byte-exact, all 94 errors caught |
| json  | 282/282 | all 279 JSON oracles matched, all 3 error-cases rejected    |

L4YAML **accepts all 308 valid inputs and rejects all 94 invalid ones**
(100% accept/reject), and emits the expected events/JSON for every valid test
(L4YAML v0.5.0, yaml-test-suite data as of 2026-07).
