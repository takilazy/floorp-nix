
#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq

set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

currentVersion=$(jq -er '.version' sources.json)

headers=()
if [[ -n ${GITHUB_TOKEN:-} ]]; then
    headers=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi

release=$(curl -fsSL --retry 3 "${headers[@]}" \
  "https://api.github.com/repos/Floorp-Projects/Floorp/releases/latest")

latestVersion=$(jq -er '.tag_name | ltrimstr("v")' <<< "$release")

if [[ "$currentVersion" == "$latestVersion" ]]; then
    echo "Floorp is up-to-date: $currentVersion"
    exit 0
fi

echo "Updating Floorp: $currentVersion -> $latestVersion"

tmp=$(mktemp ./sources.json.XXXXXX)
trap 'rm -f "$tmp"' EXIT

jq -e '
  {
    version: (.tag_name | ltrimstr("v")),
    sources: (
      .assets
      | map(
          select(
            .name == "floorp-linux-x86_64.tar.xz" or
            .name == "floorp-linux-aarch64.tar.xz" or
            .name == "floorp-macOS-universal.dmg"
          )
          | {
              key: (
                if .name == "floorp-linux-x86_64.tar.xz"
                then "x86_64-linux"
                elif .name == "floorp-linux-aarch64.tar.xz"
                then "aarch64-linux"
                else "aarch64-darwin"
                end
              ),
              value: {
                url: .browser_download_url,
                sha256: (.digest | sub("^sha256:"; ""))
              }
            }
        )
      | from_entries
    )
  }
  | select(
      (.sources | has("x86_64-linux") and has("aarch64-linux"))
      and
      all(.sources[]; .sha256 | test("^[a-f0-9]{64}$"))
    )
' <<< "$release" > "$tmp"

mv "$tmp" sources.json

echo "Successfully updated to Floorp $latestVersion"
