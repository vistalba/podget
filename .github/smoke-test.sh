#!/usr/bin/env bash
# Smoke test for the podget image.
# Called by .github/workflows/docker.yml with the locally built image as $1.
# Serves a minimal podcast feed locally and checks that podget downloads
# the episode. Also checks that the de_CH.UTF-8 locale is available.
set -euo pipefail

IMAGE="$1"
PORT=8765
WORKDIR="$(mktemp -d)"
SERVER_PID=""

cleanup() {
  [ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null || true
  rm -rf "$WORKDIR"
}
trap cleanup EXIT

mkdir -p "$WORKDIR/www"
head -c 1024 /dev/urandom > "$WORKDIR/www/episode1.mp3"
cat > "$WORKDIR/www/feed.xml" <<FEED
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0">
  <channel>
    <title>Smoke Test</title>
    <item>
      <title>Episode 1</title>
      <enclosure url="http://127.0.0.1:$PORT/episode1.mp3" length="1024" type="audio/mpeg"/>
    </item>
  </channel>
</rss>
FEED

python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$WORKDIR/www" >/dev/null 2>&1 &
SERVER_PID=$!
sleep 1

echo "Running podget against the local feed..."
docker run --rm --network host --entrypoint bash "$IMAGE" -c "
  set -e
  locale -a | grep -qix 'de_CH.utf8' || { echo 'FAIL: locale de_CH.UTF-8 missing'; exit 1; }
  echo 'OK:   locale de_CH.UTF-8 available'
  podget --version
  podget -d /tmp/cfg --create-config podgetrc >/dev/null || true
  test -f /tmp/cfg/podgetrc
  echo 'http://127.0.0.1:$PORT/feed.xml Smoke Test' > /tmp/cfg/serverlist
  podget -d /tmp/cfg || true
  echo '--- downloaded files ---'
  find \"\$HOME/POD\" -type f
  find \"\$HOME/POD\" -type f -name 'episode1.mp3' | grep -q .
" || { echo "FAIL: podget did not download the episode"; exit 1; }

echo "OK:   episode downloaded"
echo "Smoke test passed."
