#!/bin/sh
# Package a linux-release build as Skate3Recomp-Linux.zip.
#
# Usage:
#   tools/package_linux.sh [--dry-run] [build-dir]
#   tools/package_linux.sh --help
#
# build-dir defaults to out/build/linux-release. The zip holds a
# Skate3Recomp-Linux folder with the executable, the runtime library and the
# GPU plugin library, and is written to out/release.

set -eu

usage() {
    cat <<'USAGE'
Usage: tools/package_linux.sh [--dry-run] [build-dir]
       tools/package_linux.sh --help

Options:
  --dry-run   Check required build files and show packaging steps without
              creating, deleting, or modifying files.
  --help      Show this help message.

Arguments:
  build-dir   Directory containing the Linux release build
              (default: out/build/linux-release).
USAGE
}

dry_run=false
build_dir=out/build/linux-release
build_dir_set=false

for arg in "$@"; do
    case "$arg" in
        --dry-run)
            if [ "$dry_run" = true ]; then
                echo "package_linux: --dry-run may only be specified once" >&2
                exit 2
            fi
            dry_run=true
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        --*)
            echo "package_linux: unknown option: $arg" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [ "$build_dir_set" = true ]; then
                echo "package_linux: only one build directory may be specified" >&2
                usage >&2
                exit 2
            fi
            build_dir=$arg
            build_dir_set=true
            ;;
    esac
done

files="skate3 librexruntime.so librexgpu-xenos.so"

for f in $files; do
    if [ ! -f "$build_dir/$f" ]; then
        echo "package_linux: $build_dir/$f is missing; build the linux-release preset first" >&2
        exit 1
    fi
done

stage=out/release/Skate3Recomp-Linux
archive=out/release/Skate3Recomp-Linux.zip

if [ "$dry_run" = true ]; then
    echo "package_linux: dry run; no files will be changed"
    echo "package_linux: build directory: $build_dir"
    echo "package_linux: required files:"
    for f in $files; do
        echo "  $build_dir/$f"
    done
    echo "package_linux: would recreate staging directory: $stage"
    echo "package_linux: would create archive: $archive"
    exit 0
fi

if ! command -v zip >/dev/null 2>&1; then
    echo "package_linux: zip command not found; install zip and try again" >&2
    exit 1
fi

rm -rf "$stage" "$archive"
mkdir -p "$stage"

for f in $files; do
    cp "$build_dir/$f" "$stage/"
    chmod 755 "$stage/$f"
done

(cd out/release && zip -q -r -X Skate3Recomp-Linux.zip Skate3Recomp-Linux)
echo "package_linux: wrote $archive"
