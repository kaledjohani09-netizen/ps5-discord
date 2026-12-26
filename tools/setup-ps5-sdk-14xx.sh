#!/usr/bin/env bash
# Build an isolated PS5 Payload SDK candidate from a fixed upstream commit.
# This is a toolchain candidate only; it does not declare or prove app compatibility.
# Selected revision includes upstream kernel entries for firmware 14.23, 14.40, and 14.42.
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
sdk_commit=dfcd88c5b30c6afd60a8ee771e46fef23e6a6aa0
sdk_url=https://github.com/ps5-payload-dev/sdk.git
sdk_root="$root/.deps/ps5-payload-sdk-14xx"
sdk_source="$root/.deps/sdk-src/ps5-payload-sdk-$sdk_commit"

for command in git make cmake python3 wget tar; do
    command -v "$command" >/dev/null || {
        echo "missing required command: $command" >&2
        exit 2
    }
done

llvm_config=${LLVM_CONFIG:-}
if [[ -z $llvm_config ]]; then
    for candidate in llvm-config-23 llvm-config-22 llvm-config-21 llvm-config-20 \
        llvm-config-19 llvm-config-18 llvm-config-17 llvm-config; do
        if command -v "$candidate" >/dev/null 2>&1; then
            llvm_config=$(command -v "$candidate")
            break
        fi
    done
fi
if [[ -z $llvm_config && -x "$root/tools/llvm-config" ]]; then
    llvm_config="$root/tools/llvm-config"
fi
[[ -n $llvm_config ]] || {
    echo "missing llvm-config (or a usable clang/LLVM installation)" >&2
    exit 2
}
if [[ ! -x $llvm_config ]]; then
    llvm_config=$(command -v "$llvm_config" || true)
fi
[[ -x $llvm_config ]] || {
    echo "LLVM_CONFIG is not executable or cannot be resolved: ${LLVM_CONFIG:-$llvm_config}" >&2
    exit 2
}
llvm_config=$(realpath "$llvm_config")
llvm_bindir=$("$llvm_config" --bindir)
for tool in clang llvm-ar ld.lld; do
    [[ -x "$llvm_bindir/$tool" ]] || {
        echo "LLVM tool missing from $llvm_bindir: $tool" >&2
        exit 2
    }
done

if [[ -f "$sdk_root/.upstream-commit" &&
    $(<"$sdk_root/.upstream-commit") == "$sdk_commit" &&
    -x "$sdk_root/bin/prospero-clang" && -x "$sdk_root/bin/prospero-clang++" &&
    -x "$sdk_root/bin/prospero-lld" && -f "$sdk_root/target/lib/libc++.a" ]]; then
    echo "PS5 Payload SDK candidate already matches $sdk_commit at $sdk_root"
    exit 0
fi

mkdir -p "$(dirname "$sdk_source")"
if [[ ! -d "$sdk_source/.git" ]]; then
    rm -rf -- "$sdk_source"
    git init -q "$sdk_source"
    git -C "$sdk_source" remote add origin "$sdk_url"
fi
git -C "$sdk_source" remote set-url origin "$sdk_url"
git -C "$sdk_source" fetch --quiet --depth=1 origin "$sdk_commit"
git -C "$sdk_source" checkout --quiet --force --detach FETCH_HEAD
actual_commit=$(git -C "$sdk_source" rev-parse HEAD)
[[ $actual_commit == "$sdk_commit" ]] || {
    echo "SDK source revision mismatch: expected $sdk_commit, got $actual_commit" >&2
    exit 1
}

staging=$(mktemp -d "$root/.deps/ps5-payload-sdk-14xx.stage.XXXXXX")
cleanup() { rm -rf -- "$staging"; }
trap cleanup EXIT

printf 'Building PS5 Payload SDK source %s with %s\n' "$sdk_commit" "$llvm_config"
LLVM_CONFIG="$llvm_config" make -C "$sdk_source" DESTDIR="$staging" install
PS5_PAYLOAD_SDK="$staging" bash "$sdk_source/libcxx.sh"

for path in bin/prospero-clang bin/prospero-clang++ bin/prospero-lld \
    target/include target/lib/libc++.a target/lib/libc++abi.a target/lib/libunwind.a; do
    [[ -e "$staging/$path" ]] || {
        echo "SDK install is incomplete; missing $path" >&2
        exit 1
    }
done
printf '%s\n' "$sdk_commit" > "$staging/.upstream-commit"

backup="$sdk_root.backup.$$"
rm -rf -- "$backup"
if [[ -e "$sdk_root" ]]; then
    mv -- "$sdk_root" "$backup"
fi
if mv -- "$staging" "$sdk_root"; then
    rm -rf -- "$backup"
else
    [[ ! -e "$backup" ]] || mv -- "$backup" "$sdk_root"
    exit 1
fi
trap - EXIT

echo "PS5 Payload SDK candidate installed at $sdk_root"
echo "Pinned upstream commit: $sdk_commit"
echo "Not a compatibility declaration; console validation remains outstanding."
