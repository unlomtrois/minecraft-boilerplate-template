# Minecraft Mod Boilerplate — Build & Dev Tooling

Reproducible, no-Java-on-your-host build tooling for Gradle-based Minecraft mods
(NeoForge + Fabric multiloader by default). Drop these files into a mod repo to get:

- **Containerized builds** — `docker compose run --rm build` produces the loader
  jars in `./dist/` with no JDK/Gradle installed on your machine.
- **Dev container** — "Reopen in Container" in VS Code for an isolated JDK 21 +
  Gradle workspace.
- **CI** — `build.yml` compiles + tests on every push/PR and uploads the jars.
- **Releases** — `release.yml` reuses the build workflow and publishes a GitHub
  release from the jars it verified.

This repo is **tooling only** — it does not contain a mod. Copy the files into
your mod project (which provides `settings.gradle`, the loader modules, the
Gradle wrapper, etc.).

## Quick start

```sh
# Build the jars into ./dist (no host Java needed)
docker compose run --rm build

# Or open the dev container in VS Code:  Command Palette → "Reopen in Container"
```

For releases: push the repo to GitHub, then **Actions → Release → Run workflow**,
enter a tag (e.g. `v1.0.0`). CI (`Build`) runs automatically on pushes/PRs.

## Customize per project

Search for `CUSTOMIZE` comments. The values that must match your project:

| What | Where | Default |
|------|-------|---------|
| **Gradle version** (pin to `gradle-wrapper.properties`) | `Dockerfile` (`FROM gradle:<ver>-jdk21`), `.devcontainer/devcontainer.json` (`gradleVersion`), `.github/workflows/build.yml` (`gradle-version`) | `8.9` |
| **JDK version** | same three files | `21` |
| **Loader module names** (jar output dirs) | `compose.yaml` (the `find`), `build.yml` (cache `path` + upload steps) | `neoforge`, `fabric` |
| Image / volume names (cosmetic) | `compose.yaml` | `mc-mod-build`, `gradle-cache` |

Single-loader mod? Replace `neoforge/build/libs fabric/build/libs` with
`build/libs` and keep one upload step.

## Gotchas baked in (why these files look the way they do)

- **`network_mode: host` / `--network=host`** — the Docker bridge can mangle
  large Gradle downloads from snapshot repos (reads time out while the host
  downloads fine), most reliably behind a VPN like Tailscale (bridge MTU vs.
  tunnel MTU). Host networking sidesteps it. Remove if you never hit timeouts.
- **The `chown` at the end of the build command** — the `gradle` image runs as
  root, so jars and `.gradle/`/`build/` dirs would otherwise be left root-owned
  on your host (undeletable, and unusable by the non-root dev container). The
  build hands them back to the workspace owner. It uses inline `$(...)` because
  Docker Compose would interpolate a `$var` itself.
- **Gradle pinned, not via the wrapper jar** — the wrapper jar is often
  gitignored/absent, so the tooling installs a fixed Gradle version instead of
  relying on `./gradlew`. Keep the pin in sync with the wrapper properties.
- **Mixins (multiloader)** — Fabric (intermediary names) needs `remap = true`;
  NeoForge (official names) needs no refmap and the SpongePowered mixin AP
  should not be on its `annotationProcessor` classpath. Mixins targeting
  third-party mod classes use `remap = false`. Not enforced by this tooling,
  but it's the regression most likely to break a clean build — which is exactly
  why CI runs a full `gradle build`.
- **Cache skips the build on unchanged inputs** — `build.yml` caches the jars
  keyed by a source hash; a cache hit skips `gradle build` (and its tests),
  since an identical source state already passed in the run that filled the
  cache.
