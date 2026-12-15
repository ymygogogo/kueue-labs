#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
code(){ printf '\n```\n'; cat "$1"; printf '```{{exec}}\n'; }
pair(){
  jq -r ".zh.$1" "$course"
  printf '\n<details>\n<summary>English</summary>\n\n'
  jq -r ".en.$1" "$course"
  printf '\n</details>\n'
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
  cp "$course" templates/version "$stage"
  cp scripts/lab.sh "$stage/lab"
  cp scripts/check.sh "$stage/check"
  chmod 755 "$stage"/{lab,check}
  if [[ -s templates/sha256 ]]; then cp templates/sha256 "$stage"; fi
  cp resources/training.yaml "$stage/resources"
  cp templates/foreground.sh "$out"
  jq '{title:(.id+". "+.title),description:(.zh.intro+" "+.en.intro),
    backend:{imageid:"kubernetes-kubeadm-2nodes"},details:{
    intro:{text:"intro.md",background:"background.sh",foreground:"foreground.sh"},
    steps:([{title:"准备环境 | Environment",text:"environment/text.md",verify:"environment/verify.sh"}]+
    (.steps|to_entries|map((.key+1|tostring) as $i|{title:.value,text:($i+"/text.md"),verify:($i+"/verify.sh")}))),
    finish:{text:"finish.md"}}}' "$course" > "$out/index.json"
  {
    pair intro
    pair plan
    echo 'CPU 模拟算力配额，不提供 GPU。折叠区查看英文，终端语言独立切换。'
    echo 'CPU simulates quota only. Expand English inline. Switch terminal messages independently.'
    printf '\n`lab lang en`{{exec}}\n\n`lab lang zh`{{exec}}\n'
  } > "$out/intro.md"
  step environment
  {
    cat templates/setup.md
    sed "s/\$(cat version)/$(cat templates/version)/g" templates/manual.sh > "$tmp/manual.sh"
    code "$tmp/manual.sh"
    echo '2. 服务端应用清单并等待控制器。检查就绪后端和模拟请求，失败时检查 lab inspect webhook。'
    echo 'Apply server-side and wait. Check ready endpoints and a dry-run request. On failure inspect lab inspect webhook.'
    code templates/apply.sh
    while read -r dep; do
      cp "resources/$dep.yaml" "$stage/resources"
      yq -o=json '.' "resources/$dep.yaml" > "$stage/resources/$dep.yaml.json"
      example "$dep"
      printf '\n`kubectl apply -f /opt/kueue-labs/resources/%s.yaml`{{exec}}\n' "$dep"
    done < <(jq -r '.deps[]' "$course")
    echo '## C · 检查安装结果 / Inspect installation'
    echo '确认 Controller 可用、Webhook 就绪和队列 Active。未收敛时稍后重新 CHECK。'
    echo 'Expect an available controller, ready webhook and active queues where applicable. Retry CHECK after reconciliation.'
    printf '\n```\nlab inventory\nlab status\nlab check environment\n```{{exec}}\n'
  } > "$out/environment/text.md"
  for i in $(seq 1 "$(jq '.steps|length' "$course")"); do
    step "$i"
    {
      pair "body[$((i-1))]"
      while read -r path; do
        cp "resources/$path.yaml" "$stage/resources"
        example "$path"
      done < <(sed -n 's|^kubectl apply -f /opt/kueue-labs/resources/\(.*\).yaml$|\1|p' "$lesson/$i.sh")
      code "$lesson/$i.sh"
      printf '\n### 验证与排查 / Check and troubleshoot\n\n`lab check %s`{{exec}}\n\n' "$i"
      pair "hints[\"$i\"]"
    } > "$out/$i/text.md"
  done
  {
    pair finish
    echo '[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)'
  } > "$out/finish.md"
  if [[ ${LAYOUT:-fold} == plain ]]; then
    sed -i '/^<details>$/d;/^<\/details>$/d;s/^<summary>English<\/summary>$/**English**/' "$out"/*.md "$out"/*/*.md
  fi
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
