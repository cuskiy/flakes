set -eu
# Build the filesystem under a temporary name; never reformat an existing image.
image=${1:?image path}
bytes=${2:?capacity in bytes}
if [ -e "$image" ]; then
    if [ ! -f "$image" ] || [ "$(stat -c %s -- "$image")" != "$bytes" ]; then
        echo 'Unexpected paste image size or type; refusing to mount or reformat it.' >&2
        exit 1
    fi
    exit 0
fi
umask 077
tmp=$(mktemp "${image}.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
truncate -s "$bytes" "$tmp"
mkfs.ext4 -q -m 0 -L pastes "$tmp"
mv -T -- "$tmp" "$image"
