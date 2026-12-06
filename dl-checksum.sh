#!/usr/bin/env sh
set -e
MIRROR=https://github.com/pulumi/kubespy/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    lchecksums=$1
    ver=$2
    os=$3
    arch=$4
    archive_type=tar.gz
    platform="$os-$arch"
    file="kubespy-v${ver}-${platform}.${archive_type}"
    url="${MIRROR}/v${ver}/$file"

    sum=$(awk -v f="$file" '$2 == f {print $1}' "$lchecksums")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: no valid sha256 for $file in checksums.txt of v$ver" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dlver () {
    ver=$1
    # https://github.com/pulumi/kubespy/releases/download/v0.6.0/checksums.txt
    rchecksums="${MIRROR}/v${ver}/checksums.txt"
    lchecksums="${DIR}/kubespy-${ver}-checksums.txt"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksums" "$rchecksums"; then
        echo "ERROR: failed to download $rchecksums" >&2
        exit 1
    fi
    printf "  # %s\n" "$rchecksums"
    printf "  '%s':\n" "$ver"
    dl "$lchecksums" "$ver" darwin amd64
    dl "$lchecksums" "$ver" darwin arm64
    dl "$lchecksums" "$ver" linux amd64
    dl "$lchecksums" "$ver" linux arm64
    dl "$lchecksums" "$ver" windows amd64
}

for v in "${@:-0.6.3}"; do
    dlver "$v"
done
