#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
code(){ printf '\n```\n'; cat "$1"; printf '```{{exec}}\n'; }
# Keep both selectors visible on entry. Commands are shared outside the group.
prose(){
  local section=$1 number=${2:-} locale label
  for locale in zh en; do
    if [[ $locale == en ]]; then
      printf '<details name="language" open>\n<summary>English</summary>\n\n'
      label='Troubleshooting'
    else
      printf '<details name="language">\n<summary>简体中文</summary>\n\n'
      label='排查建议'
    fi
    case $section in
      intro)
        jq -r --arg l "$locale" '.[$l] | .intro,"",.plan' "$course"
        if [[ $locale == en ]]; then
          printf '\n**Lab** · Two Kubernetes nodes. CPU requests simulate GPU quotas. No GPUs are attached.\n'
        else
          printf '\n**实验环境** · 双节点 Kubernetes 集群，使用 CPU 请求模拟 GPU 配额，不提供真实 GPU。\n'
        fi;;
      environment) cat "templates/setup.$locale.md";;
      exercise)
        jq -r --arg l "$locale" --arg n "$number" --arg heading "$label" '
          .[$l] | .body[($n|tonumber)-1], "", ("**"+$heading+"**"), "", .hints[$n]' "$course";;
      finish) jq -r --arg l "$locale" '.[$l].finish' "$course";;
    esac
    printf '\n</details>\n\n'
  done
}
example(){
  printf '\n**%s**\n\n```yaml\n' "$1"
  cat "resources/$1.yaml"
  printf '```\n'
}
step(){
  mkdir -p "$out/$1"
  printf '#!/usr/bin/env bash\nexec /usr/local/bin/lab check %s\n' "$1" > "$out/$1/verify.sh"
}
for lesson in lessons/"${LAB:-}"*; do
  course=$lesson/course.json
  jq -e '.steps|length>0' "$course" >/dev/null
  name=${lesson##*/}
  out=$tmp/$name
  stage=$tmp/files-$name
  mkdir -p "$stage/resources" "$out"
  jq '{id,deps,en:{plan:.en.plan,hints:.en.hints}}' "$course" > "$stage/course.json"
  cp templates/version "$stage"
  cp scripts/lab.sh "$stage/lab"
  cp scripts/check.sh "$stage/check"
  chmod 755 "$stage"/{lab,check}
  if [[ -s templates/sha256 ]]; then cp templates/sha256 "$stage"; fi
  cp resources/training.yaml "$stage/resources"
  cp templates/foreground.sh "$out"
  jq '{title:(.id+". "+.title),description:.en.intro,
    backend:{imageid:"kubernetes-kubeadm-2nodes"},details:{
    intro:{text:"intro.md",background:"background.sh",foreground:"foreground.sh"},
    steps:([{title:"Environment setup",text:"environment/text.md",verify:"environment/verify.sh"}]+
    (.steps|to_entries|map((.key+1|tostring) as $i|{title:.value,text:($i+"/text.md"),verify:($i+"/verify.sh")}))),
    finish:{text:"finish.md"}}}' "$course" > "$out/index.json"
  prose intro > "$out/intro.md"
  step environment
  {
    prose environment
    printf '`lab plan --full`{{exec}}\n\n## A · Guided install\n\n`lab install`{{exec}}\n\n## B · Manual install\n'
    sed "s/\$(cat version)/$(cat templates/version)/g" templates/manual.sh > "$tmp/manual.sh"
    code "$tmp/manual.sh"
    code templates/apply.sh
    while read -r dep; do
      cp "resources/$dep.yaml" "$stage/resources"
      yq -o=json '.' "resources/$dep.yaml" > "$stage/resources/$dep.yaml.json"
      example "$dep"
      printf '\n`kubectl apply -f /opt/kueue-labs/resources/%s.yaml`{{exec}}\n' "$dep"
    done < <(jq -r '.deps[]' "$course")
    echo '## C · Verify'
    printf '\n```\nlab inventory\nlab status\nlab check environment\n```{{exec}}\n'
  } > "$out/environment/text.md"
  for i in $(seq 1 "$(jq '.steps|length' "$course")"); do
    step "$i"
    {
      prose exercise "$i"
      while read -r path; do
        cp "resources/$path.yaml" "$stage/resources"
        example "$path"
      done < <(sed -n 's|^kubectl apply -f /opt/kueue-labs/resources/\(.*\).yaml$|\1|p' "$lesson/$i.sh")
      code "$lesson/$i.sh"
      printf '\n`lab check %s`{{exec}}\n' "$i"
    } > "$out/$i/text.md"
  done
  {
    prose finish
    echo '[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)'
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
