#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for f in resources/*.yaml .github/workflows/*.yaml; do yq eval '.' "$f" >/dev/null; done
for f in scripts/*.sh tests/*.sh templates/{manual,gpu,apply,foreground}.sh lessons/*/*.sh; do bash -n "$f"; done
if command -v shellcheck >/dev/null; then
  shellcheck -s bash -S warning scripts/*.sh tests/*.sh templates/{manual,gpu,apply,foreground}.sh lessons/*/*.sh
else
  echo 'ShellCheck unavailable (NOT RUN)'
  [[ ${CI:-} != true ]]
fi
for src in lessons/"${LAB:-}"*; do
  slug=${src##*/}
  jq -e '(.diagram|length>0) and ((.steps|length) as $n | (.observe|type=="array" and all(.[]; .>=1 and .<=$n)) and (.recap|length>0 and all(.[]; .>=1 and .<=$n)) and (.zh.steps|length==$n) and ([.title,.zh.title,.steps[],.zh.steps[]]|all(.[];type=="string" and length>0)) and ([.zh,.en] | all(.[];
    (.why|length)==$n and (.expected|length)==$n and (.questions|length>=2) and (.body|length)==$n and (.hints|length)==($n+1) and
    ([.intro,.plan,.finish,.production,.why[],.expected[],.questions[],.body[],.hints[]]|all(.[];type=="string" and length>0)))))' "$src/course.json" >/dev/null
  jq -e '
    . as $c | (.steps|length) as $n |
    ((.zh.shortcut // {} | keys)==(.en.shortcut // {} | keys)) and
    all([.zh,.en][]; (.hints | keys | sort)==(["environment"]+[range(1;$n+1)|tostring]|sort)) and
    (.zh.sections|length)==$n and (.en.sections|length)==$n and
    all(range($n); . as $i |
      ($c.zh.sections[$i]|keys_unsorted)==($c.en.sections[$i]|keys_unsorted) and
      all([$c.zh.sections[$i],$c.en.sections[$i]][];
        length>0 and all(.[]; [.title,.before,.after]|all(.[];type=="string" and length>0))))' "$src/course.json" >/dev/null
  test "$(find "$src" -name '[0-9]*.sh' | wc -l)" -eq "$(jq '.steps|length' "$src/course.json")"
  for locale in en zh; do
    if [[ $locale == en ]]; then
      d=dist/$slug
      peer=$slug-zh
      active=English
    else
      d=dist/$slug-zh
      peer=$slug
      active=中文
    fi
    grep -Fq "<strong>$active</strong>" "$d/intro.md"
    grep -Fq "href=\"https://killercoda.com/kueue/scenario/$peer\"" "$d/intro.md"
    test -s "dist/$peer/index.json"
    if [[ $locale == en ]]; then
      if grep -P '\p{Han}' "$d/index.json"; then exit 1; fi
    else
      jq -e '[.title,.description,.details.steps[].title]|all(.[];test("[一-龥]"))' "$d/index.json" >/dev/null
    fi
    jq -e '.backend.imageid=="kubernetes-kubeadm-2nodes" and (.details.steps|length>=2)' "$d/index.json" >/dev/null
    while read -r path; do
      test -s "$d/$path" || { echo "Missing $d/$path"; exit 1; }
      if [[ $path == *.sh ]]; then bash -n "$d/$path"; fi
    done < <(jq -r '.details|.intro[],.finish[],(.steps[]|.text,.verify)' "$d/index.json")
    stage=$tmp/$slug-$locale
    mkdir "$stage"
    sed '1,/^base64 -d/d;/^ARCHIVE$/,$d' "$d/background.sh" | base64 -d | tar xz -C "$stage"
    jq 'map_values(del(.zh))' templates/tools.json | cmp - "$stage/tools.json"
    cmp scripts/lab.sh "$stage/lab"
    cmp scripts/observe.sh "$stage/observe.sh"
    cmp scripts/check.sh "$stage/check"
    cmp scripts/gpu.sh "$stage/gpu.sh"
    [[ $(find "$stage/nodes" -name "*.yaml" | wc -l) == 8 ]]
    for node in "$stage"/nodes/*.yaml; do yq -e '.status.capacity."nvidia.com/gpu" == "8"' "$node" >/dev/null; done
    if grep -Pn '[\p{Han}]|lab lang ' "$stage"/{lab,check,gpu.sh,observe.sh,tools.json,course.json} "$d"/{foreground.sh,background.sh} "$src"/*.sh; then
      echo "Expected English-only metadata and runtime files" >&2
      exit 1
    fi
    for f in "$d"/*.md "$d"/*/*.md; do
      if grep -Eq '<details|<summary' "$f"; then exit 1; fi
      if [[ $f != "$d/intro.md" && $f != "$d/finish.md" ]] && grep -Fq '/scenario/' "$f"; then exit 1; fi
      if [[ $locale == en ]]; then
        if sed '/^<p align=/d' "$f" | grep -P '\p{Han}'; then exit 1; fi
      else
        sed '/^<p align=/d' "$f" | grep -P '\p{Han}' >/dev/null
      fi
      awk '/^```/{n++} /{{exec}}/ && !/^`.*`{{exec}}$/ {exit 1} END{if(n%2)exit 1}' "$f"
      if grep -Eq '\]\(([^h]|h[^t])' "$f"; then exit 1; fi
      while read -r path; do cmp "resources/$path" "$stage/resources/$path"; done < <(sed -n 's|.*resources/\([a-z0-9-]*.yaml\).*|\1|p' "$f")
    done
    suffix=
    if [[ $locale == zh ]]; then suffix=-zh; fi
    grep -Fq '](https://killercoda.com/kueue)' "$d/finish.md"
    for target in lessons/[0-9][0-9]-*; do
      if [[ $target > $src ]]; then
        grep -Fq "/scenario/${target##*/}$suffix)" "$d/finish.md"
        break
      fi
    done
    declare -A explained=()
    for i in $(seq 1 "$(jq '.steps|length' "$src/course.json")"); do
      f=$src/$i.sh
      page=$d/$i/text.md
      # Compare all executable blocks, excluding inert YAML and examples.
      awk '/^```/{if ($0=="```{{exec}}") printf "%s",body; body=""; next} {body=body $0 "\n"}' "$page" |
        cmp - <(sed '/^# @/d' "$f")
      grep -q '^kubectl ' "$f"
      test "$(grep -c '^# @' "$f")" -eq "$(grep -c '^```{{exec}}$' "$page")"
      if grep -Eq '^lab (check|gpu|nodes|queues|quota|jobs|workloads|summary|trace)( |$)' "$f"; then exit 1; fi
      grep -Fxq "exec /usr/local/bin/lab check $i" "$d/$i/verify.sh"
      for tool in $(awk '/^lab / && $2!="check"{print ($2=="job"?$3:$2)}' "$f"); do
        if [[ -z ${explained[$tool]:-} ]]; then
          desc=$(jq -er --arg key "$tool" --arg l "$locale" '.[$key][$l] | select(length>0)' templates/tools.json)
          grep -Fq "$desc" "$page"
          explained[$tool]=1
        fi
      done
    done
    echo "OK $d"
  done
  for runtime in dist/"$slug"/*.sh dist/"$slug"/*/verify.sh; do
    cmp "$runtime" "dist/$slug-zh/${runtime#dist/$slug/}"
  done
done
