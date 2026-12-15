#!/usr/bin/env bash
set -euo pipefail
tag=$(cat templates/version)
url=https://github.com/kubernetes-sigs/kueue/releases/download/$tag/manifests.yaml
digest=$(curl -fsSL --retry 3 -H "Authorization: Bearer ${GH_TOKEN:?}" "https://api.github.com/repos/kubernetes-sigs/kueue/releases/tags/$tag" |
jq -er '.assets[]|select(.name=="manifests.yaml")|.digest|capture("^sha256:(?<hex>[0-9a-f]{64})$").hex')
actual=$(curl -fsSL --retry 3 "$url" | sha256sum)
test "${actual%% *}" = "$digest"
echo "$digest" > templates/sha256
