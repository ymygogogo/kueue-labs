#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
code(){ printf '\n```\n'; cat "$1"; printf '```{{exec}}\n'; }
base=https://killercoda.com/kueue/scenario
prose(){
  local section=$1 number=${2:-}
  case $section in
    intro)
      if [[ $locale == en ]]; then
        printf '<p align="center"><strong>English</strong> | <a href="%s/%s-zh">中文</a></p>\n\n' "$base" "$slug"
      else
        printf '<p align="center"><a href="%s/%s">English</a> | <strong>中文</strong></p>\n\n' "$base" "$slug"
      fi
      jq -r --arg l "$locale" '.[$l] | .intro,"",.plan' "$course"
      if [[ $locale == en ]]; then
        printf '\n**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.\n'
      else
        printf '\n**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。\n'
      fi;;
    environment) cat "templates/setup.$locale.md";;
    exercise)
      jq -r --arg l "$locale" --argjson i "$number" '
        (if $l=="zh" then .zh else . end).steps[$i-1] | "## "+.' "$course"
      echo
      jq -r --arg l "$locale" --argjson i "$number" '.[$l].body[$i-1]' "$course";;
    result)
      jq -r --arg l "$locale" --argjson i "$number" --arg expected "$expected" '
        .[$l] | "", ("**"+$expected+"**"), "", ("> "+.expected[$i-1]), "", .why[$i-1], (.interpretation[$i|tostring] | select(.) | "",.)' "$course";;
    finish)
      jq -r --arg l "$locale" --arg completed "$done_title" --arg review "$review" '
        ("## "+$completed+" · "+.id), "", .[$l].finish, "",
        (.recap[] as $i | "- ✓ "+.[$l].expected[$i-1]), "",
        .[$l].production,"",("## "+$review), "", (.[$l].questions[] | "- "+.), ""' "$course"
      if [[ -n $next ]]; then
        title=$(jq -r --arg l "$locale" '.id+" "+(if $l=="zh" then .zh.title else .title end)' "$next/course.json")
        printf '**[%s → %s](%s/%s%s)**\n\n%s\n\n' "$continue_label" "$title" "$base" "${next##*/}" "$suffix" "$fresh"
      fi
      printf '[%s](%s)\n\n---\n\n' "$catalog" "${base%/scenario}";;
  esac
}
# A section has one independent click target and localized guidance around it.
render_step(){
  local i=$1 part line tool manifest file="$lesson/$1.sh"
  local -a sections=()
  local -A blocks=()
  while IFS= read -r line; do
    if [[ $line == '# @'* ]]; then
      part=${line#* @}
      [[ $part =~ ^[a-z][-a-z0-9]*$ && -z ${blocks[$part]+x} ]] || return 1
      sections+=("$part")
      blocks[$part]=''
    else
      blocks[$part]+="$line"$'\n'
    fi
  done < "$file"
  prose exercise "$i"
  jq -e --arg l "$locale" --argjson i "$i" --args '
    .[$l].sections[$i-1] | keys_unsorted==$ARGS.positional' "${sections[@]}" < "$course" >/dev/null ||
    { echo "Section order mismatch: $file ($locale)" >&2; return 1; }
  for part in "${sections[@]}"; do
    [[ -n ${blocks[$part]} ]] || return 1
    jq -er --arg l "$locale" --argjson i "$i" --arg p "$part" '
      .[$l].sections[$i-1][$p] | "", ("### "+.title), "", .before' "$course"
    while read -r manifest; do
      cp "resources/$manifest.yaml" "$stage/resources/"
      if jq -e --arg m "$manifest" '(.inline // []) | index($m)!=null' "$course" >/dev/null && [[ -z ${seen[yaml-$manifest]:-} ]]; then
        printf '\n```yaml\n'
        cat "resources/$manifest.yaml"
        printf '```\n'
        seen[yaml-$manifest]=1
      fi
    done < <(sed -n 's|^kubectl apply -f /opt/kueue-labs/resources/\([a-z0-9-]*\).yaml$|\1|p' <<<"${blocks[$part]}")
    for tool in $(awk '/^lab /{print ($2=="job" ? $3 : $2)}' <<<"${blocks[$part]}"); do
      if [[ -z ${seen[$tool]:-} ]]; then
        jq -er --arg k "$tool" --arg l "$locale" '
          "\n`lab "+(if $k=="complete" then "job " else "" end)+$k+"` · "+.[$k][$l]' templates/tools.json
        seen[$tool]=1
      fi
    done
    printf '\n```\n%s```{{exec}}\n' "${blocks[$part]}"
    jq -er --arg l "$locale" --argjson i "$i" --arg p "$part" '
      .[$l].sections[$i-1][$p] | "", .after' "$course"
  done
  prose result "$i"
  jq -r --arg l "$locale" --arg i "$i" --arg heading "$label" '
    "", ("**"+$heading+"**"), "", .[$l].hints[$i], (.[$l].shortcut[$i] | select(.) | "",.)' "$course"
}
step(){
  mkdir -p "$out/$1"
  printf '#!/usr/bin/env bash\nexec /usr/local/bin/lab check %s\n' "$1" > "$out/$1/verify.sh"
}
for lesson in lessons/"${LAB:-}"*; do
  course=$lesson/course.json
  jq -e '.steps|length>0' "$course" >/dev/null
  slug=${lesson##*/}
  next=
  for candidate in lessons/[0-9][0-9]-*; do
    if [[ $candidate > $lesson ]]; then next=$candidate; break; fi
  done
  stage=$tmp/files-$slug
  mkdir -p "$stage/resources"
  jq '{id,deps,en:{plan:.en.plan,hints:.en.hints,expected:.en.expected}}' "$course" > "$stage/course.json"
  jq 'map_values(del(.zh))' templates/tools.json > "$stage/tools.json"
  cp templates/version "$stage"
  cp scripts/lab.sh "$stage/lab"
  cp scripts/check.sh "$stage/check"
  chmod 755 "$stage"/{lab,check}
  if [[ -s templates/sha256 ]]; then cp templates/sha256 "$stage"; fi
  cp scripts/{gpu,observe}.sh "$stage/"
  bash scripts/render-nodes.sh "$stage/nodes"
  cp resources/train-a-01.yaml "$stage/resources"
  for locale in en zh; do
    if [[ $locale == en ]]; then
      name=$slug
      suffix=
      expected='Expected result'
      done_title='Lab complete'
      review='Check your understanding'
      continue_label='Next lab'
      catalog='All labs'
      fresh='The next lab opens in a fresh cluster. Install its prerequisites there.'
      label=Troubleshooting
      setup='Environment setup'
      guided='Guided install'
      manual='Manual install'
      verify=Verify
      reference='Quick Start'
    else
      name=$slug-zh
      suffix=-zh
      expected=预期结果
      done_title=实验完成
      review=思考题
      continue_label=下一章
      catalog=返回课程目录
      fresh='下一章会打开独立集群，请在新环境中安装该章依赖。'
      label=排查建议
      setup=环境准备
      guided=一键安装
      manual=手动安装
      verify=验证
      reference=快速入门
    fi
    declare -A seen=()
    out=$tmp/$name
    mkdir -p "$out"
    cp templates/foreground.sh "$out"
    jq --arg lang "$locale" --arg setup "$setup" '
      (if $lang=="zh" then .zh else . end) as $meta |
      {title:(.id+". "+$meta.title),description:.[$lang].intro,
      backend:{imageid:"kubernetes-kubeadm-2nodes"},details:{
      intro:{text:"intro.md",background:"background.sh",foreground:"foreground.sh"},
      steps:([{title:$setup,text:"environment/text.md",verify:"environment/verify.sh"}]+
      ($meta.steps|to_entries|map((.key+1|tostring) as $i|{title:.value,text:($i+"/text.md"),verify:($i+"/verify.sh")}))),
      finish:{text:"finish.md"}}}' "$course" > "$out/index.json"
    {
      prose intro
      printf '\n```text\n'
      jq -r .diagram "$course"
      printf '```\n'
    } > "$out/intro.md"
    step environment
    {
      prose environment
      printf '\n```\nkubectl config current-context\nlab plan --full\n```{{exec}}\n\n## A · %s\n\n`lab install`{{exec}}\n\n## B · %s\n' "$guided" "$manual"
      sed "s/\$(cat version)/$(cat templates/version)/g" templates/manual.sh > "$tmp/manual.sh"
      code templates/gpu.sh
      code "$tmp/manual.sh"
      code templates/apply.sh
      while read -r dep; do
        cp "resources/$dep.yaml" "$stage/resources"
        yq -o=json '.' "resources/$dep.yaml" > "$stage/resources/$dep.yaml.json"
        printf '\n**%s**\n\n' "$(yq -r '.kind + " · " + .metadata.name' "resources/$dep.yaml")"
        printf '`cat /opt/kueue-labs/resources/%s.yaml`{{exec}}\n' "$dep"
        printf '\n`lab prerequisite %s`{{exec}}\n' "$dep"
      done < <(jq -r '.deps[]' "$course")
      echo; echo "## C · $verify"
      printf '\n```\nkubectl get nodes\nkubectl get deploy -n kueue-system\nlab inventory --lab\n```{{exec}}\n'
    } > "$out/environment/text.md"
    for i in $(seq 1 "$(jq '.steps|length' "$course")"); do
      step "$i"
      {
        render_step "$i"
      } > "$out/$i/text.md"
    done
    {
      prose finish
      echo "[$reference](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)"
    } > "$out/finish.md"
    {
      cat templates/background.sh
      tar --sort=name --owner=0 --group=0 --mtime=@0 -C "$stage" -czf - . | base64
      cat templates/end.sh
    } > "$out/background.sh"
    mkdir -p dist
    [[ $name =~ ^[0-9][0-9]-[a-z0-9-]+$ ]]
    rm -rf "dist/$name"
    cp -r "$out" dist/
  done
done
