#!/usr/bin/env bash
# Download and verify an isolated OpenGL SDK candidate for firmware-14xx CI.
# This does not change the app's default OpenGL dependency.

set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
version=1.0.4
archive_sha256=503dd4b62b497b065caeb67655e3f7c949bd72f055f5d9da248c14f1d45653f3
bundle="ps5-opengl-sdk-$version"
url="https://github.com/BlackBearRevived/ps5-opengl/releases/download/v$version/$bundle.tar.gz"
cache="$root/.deps/ps5-opengl-sdk-14xx"
archive="$cache/$bundle.tar.gz"
extracted="$cache/$bundle"
prefix="$extracted/sdk"

for command in curl sha256sum tar; do
    command -v "$command" >/dev/null || {
        echo "missing required command: $command" >&2
        exit 2
    }
done

mkdir -p "$cache"
if [[ ! -f $archive ]] || ! sha256sum --check --status <<<"$archive_sha256  $archive"; then
    echo "==> [opengl] Downloading isolated SDK candidate v$version" >&2
    curl -fL --retry 3 -o "$archive.part" "$url"
    mv -- "$archive.part" "$archive"
fi
sha256sum --check --strict --status <<<"$archive_sha256  $archive"

rm -rf -- "$extracted"
tar -xzf "$archive" -C "$cache" \
    "$bundle/sdk" "$bundle/LICENSE" "$bundle/LICENSES" \
    "$bundle/THIRD_PARTY_NOTICES.md"

[[ -f $prefix/manifest.sha256 ]] || {
    echo "OpenGL SDK archive has an unexpected layout: $prefix" >&2
    exit 2
}
(cd "$prefix" && sha256sum --check --strict --quiet manifest.sha256) || {
    echo "OpenGL SDK manifest verification failed: $prefix" >&2
    exit 2
}

printf 'OpenGL SDK candidate v%s\nArchive SHA-256: %s\nManifest SHA-256: ' \
    "$version" "$archive_sha256" >&2
sha256sum "$prefix/manifest.sha256" >&2
printf '%s\n' "$prefix"
