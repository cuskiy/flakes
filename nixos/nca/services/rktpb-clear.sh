set -eu
# Published IDs are alphanumeric files. Don't race uploads still in private staging directories.
cd -- "${1:?dedicated paste directory}"
find . -xdev -maxdepth 1 -type f -regextype posix-extended -regex './[A-Za-z0-9]+' -delete
