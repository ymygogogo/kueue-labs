#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for f in resources/*.yaml .github/workflows/*.yaml; do yq eval '.' "$f" >/dev/null; done
for f in scripts/*.sh tests/*.sh templates/{manual,apply,foreground}.sh lessons/*/*.sh; do bash -n "$f"; done
if command -v shellcheck >/dev/null; then
  shellcheck -s bash -S warning scripts/*.sh tests/*.sh templates/{manual,apply,foreground}.sh lessons/*/*.sh
else
  echo 'ShellCheck unavailable (NOT RUN)'
  [[ ${CI:-} != true ]]
fi
for src in lessons/"${LAB:-}"*; do
  d=dist/${src##*/}
  jq -e '(.steps|length) as $n | [.zh,.en] | all(.[];
    (.body|length)==$n and (.hints|length)==($n+1) and
    ([.intro,.plan,.finish,.body[],.hints[]]|all(.[];type=="string" and length>0)))' "$src/course.json" >/dev/null
  jq -e '.backend.imageid=="kubernetes-kubeadm-2nodes" and (.details.steps|length>=2)' "$d/index.json" >/dev/null
  while read -r path; do
    test -s "$d/$path" || { echo "Missing $d/$path"; exit 1; }
    if [[ $path == *.sh ]]; then bash -n "$d/$path"; fi
  done < <(jq -r '.details|.intro[],.finish[],(.steps[]|.text,.verify)' "$d/index.json")
  stage=$tmp/${src##*/}
  mkdir "$stage"
  sed '1,/^base64 -d/d;/^ARCHIVE$/,$d' "$d/background.sh" | base64 -d | tar xz -C "$stage"
  cmp scripts/lab.sh "$stage/lab"
  cmp scripts/check.sh "$stage/check"
  if grep -Pn '[\p{Han}]|lab lang ' "$stage"/{lab,check,course.json} "$d"/{index.json,foreground.sh,background.sh} "$src"/*.sh; then
    echo "Expected English-only metadata and runtime files" >&2
    exit 1
  fi
  for f in "$d"/*.md "$d"/*/*.md; do
    [[ $(grep -c '^<details>$' "$f") == 1 ]]
    grep -Fxq '<summary>简体中文</summary>' "$f"
    awk '/^<details>/{inside=1} /^<\/details>/{inside=0; n++;next}
      /{{exec}}/ && inside {exit 1}
      !inside && n && /^[A-Za-z]/{body=1}
      END{if(inside || n!=1 || !body)exit 1}' "$f"
    if grep -P '[\p{Han}]' <(sed '/^<details>$/,/^<\/details>$/d' "$f"); then exit 1; fi
    awk '/^```/{n++} /{{exec}}/ && !/^`.*`{{exec}}$/ {exit 1} END{if(n%2)exit 1}' "$f"
    if grep -Eq '\]\(([^h]|h[^t])' "$f"; then exit 1; fi
    while read -r path; do cmp "resources/$path" "$stage/resources/$path"; done < <(sed -n 's|.*resources/\([a-z-]*.yaml\).*|\1|p' "$f")
  done
  for f in "$src"/*.sh; do
    i=${f##*/}
    grep -B "$(wc -l < "$f")" '^```{{exec}}' "$d/${i%.sh}/text.md" | sed '$d' | cmp - "$f"
  done
  echo "OK $d"
done
