set -eu

state=${1:?state directory}
remote=${2:?public repository URL}
assets=${3:?stagit asset directory}
mkdir -p "$state/releases"
repo=$state/mirrors/flakes
install -d -m 0700 "$state/mirrors"
if [ ! -d "$repo" ]; then
    scratch=$(mktemp -d "$state/mirrors/.clone.XXXXXX")
    trap 'rm -rf -- "$scratch"' EXIT
    git clone --quiet --bare --single-branch --branch main -- "$remote" "$scratch/flakes"
    mv -- "$scratch/flakes" "$repo"
    rmdir "$scratch"
    trap - EXIT
else
    git -C "$repo" fetch --quiet --no-tags -- "$remote" '+refs/heads/main:refs/heads/main'
fi

site=$(mktemp -d "$state/releases/site.XXXXXX")
trap 'rm -rf -- "$site"' EXIT
mkdir "$site/flakes"
stagit-index "$repo" > "$site/index.html"
(cd "$site/flakes" && stagit "$repo")
for file in style.css favicon.png logo.png; do
    cp -- "$assets/$file" "$site/$file"
    ln -s "../$file" "$site/flakes/$file"
done
chmod 0755 "$site"
ln -sfn "$site" "$state/current.next"
mv -Tf -- "$state/current.next" "$state/current"
trap - EXIT
# Only disposable generated directories live under releases; the bare repo is separate.
find "$state/releases" -mindepth 1 -maxdepth 1 -type d ! -path "$site" -exec rm -rf -- {} +
