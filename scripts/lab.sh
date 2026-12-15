#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$(readlink -f "$0")")"
version=$(cat version)
lang=$(cat language 2>/dev/null || echo zh)
log=/var/log/kueue-labs/install.log
url=https://github.com/kubernetes-sigs/kueue/releases/download/$version/manifests.yaml
sys=kueue-system
deploy=kueue-controller-manager
say(){ if [[ $lang == en ]]; then echo "$2"; else echo "$1"; fi; }
k(){ kubectl --request-timeout=6s "$@"; }
waitfor(){
  local stop=$((SECONDS+$1))
  shift
  until "$@"; do
    if ((SECONDS>=stop)); then say "等待超时 $*" "Timeout $*" >&2; return 1; fi
    say "等待中 $* ($SECONDS s)" "Waiting for $* ($SECONDS s)" >&2
    sleep 2
  done
}
nodes(){
  k get nodes -o json | jq -e '.items | length==2 and all(.[];any(.status.conditions[];.type=="Ready" and .status=="True"))' >/dev/null
}
verify(){
  local hash
  if [[ -s sha256 ]]; then hash=$(cat sha256)
  else
    hash=$(curl -fsSL --max-time 30 "https://api.github.com/repos/kubernetes-sigs/kueue/releases/tags/$version" |
      jq -er '.assets[]|select(.name=="manifests.yaml")|.digest|capture("^sha256:(?<hex>[0-9a-f]{64})$").hex') || return 1
  fi
  [[ $hash =~ ^[0-9a-f]{64}$ ]] && echo "$hash  $1" | sha256sum -c -
}
fetch(){
  if [[ ! -s manifests.yaml ]]; then
    curl -fsSL --retry 2 --max-time 30 "$url" -o "download.$$"
    verify "download.$$"
    mv "download.$$" manifests.yaml
  else verify manifests.yaml; fi
}
controller(){
  k -n "$sys" get deployment "$deploy" -o json | jq -e --arg v "$version" '
    any(.spec.template.spec.containers[]; .image|contains(":"+$v) and (split("@")[0]|endswith(":"+$v))) and
    .status.observedGeneration==.metadata.generation and .status.availableReplicas>=1' >/dev/null
}
webhook(){
  k -n "$sys" get endpointslices -o json | jq -e 'any(.items[];(.metadata.labels["kubernetes.io/service-name"]|contains("webhook")) and any(.endpoints[]?;.conditions.ready==true))' >/dev/null &&
  sed '/namespace: tenant-a/d;s/suspend: true/suspend: false/;s/name: training/name: kueue-lab-dry-run/' resources/training.yaml |
    k create --dry-run=server -n default -f - -o json | jq -e '.spec.suspend==true' >/dev/null
}
core(){
  local crd
  controller || return 1
  for crd in resourceflavors clusterqueues localqueues workloads; do
    k get crd "$crd.kueue.x-k8s.io" -o json | jq -e '
    any(.spec.versions[];.name=="v1beta2" and .served) and any(.status.conditions[];.type=="Established" and .status=="True")' >/dev/null || return 1
  done
  webhook
}
# Emit one redacted record per manifest object, including missing objects.
records(){
  local source=$1 path=$2 mode=$3
  local -a args=(create --dry-run=client --validate=false)
  if [[ $mode == live ]]; then args=(get --ignore-not-found); fi
  k "${args[@]}" -f "$path" -o json | jq -cs --arg source "$source" '
    [.[] | (if .kind=="List" then .items[] else . end) |
    {source:$source,kind,name:.metadata.name,ns:(.metadata.namespace//"-"),
    state:([.status.conditions[]? | select(.type=="Available" or .type=="Active" or .type=="Established") | .type+"="+.status][0]//.status.phase//"Present")}]'
}
deps(){ jq -r '.deps[]' course.json; }
report(){
  local path source expected actual result='[]'
  for path in manifests.yaml $(deps); do
    source=KUEUE
    if [[ $path != manifests.yaml ]]; then source=PREREQUISITE; path=resources/$path.yaml; fi
    # Before the CRDs exist kubectl cannot even map a client-side dry run.
    if [[ -f $path.json ]] && jq -e '.apiVersion|startswith("kueue.x-k8s.io/")' "$path.json" >/dev/null &&
       [[ -z $(k get crd "$(jq -r '.kind|ascii_downcase' "$path.json")s.kueue.x-k8s.io" --ignore-not-found -o name) ]]; then
      expected=$(jq -c '[{source:"PREREQUISITE",kind,name:.metadata.name,ns:(.metadata.namespace//"-")}]' "$path.json")
      actual='[]'
    else
      expected=$(records "$source" "$path" desired)
      actual=$(records "$source" "$path" live)
    fi
    result=$(jq -cn --argjson r "$result" --argjson e "$expected" --argjson a "$actual" '
      def key:[.kind,.ns,.name];
      $r+[$e[] as $x|([$a[]|select(key==($x|key))][0]//($x+{state:"Missing"}))]')
  done
  if [[ ${1:-} != --plan ]]; then
    local n live found
    for n in tenant-a tenant-b; do
      found=$(k get ns "$n" --ignore-not-found -o name); if [[ -z $found ]]; then continue; fi
      live=$(k -n "$n" get jobs,workloads.kueue.x-k8s.io,pods -o json |
        jq -c '[.items[]|{kind,name:.metadata.name,ns:.metadata.namespace,
          source:(if any(.metadata.ownerReferences[]?;.controller==true) then "CONTROLLER"
            elif .kind=="Job" and .metadata.labels["kueue.x-k8s.io/queue-name"]=="default" then "EXERCISE" else "UNKNOWN" end),
          state:(.status.phase//([.status.conditions[]?|select(.status=="True")|.type]|join(","))|if .=="" then "Present" else . end)}]')
      result=$(jq -cn --argjson r "$result" --argjson a "$live" '$r+$a')
    done
  fi
  case ${1:-} in
    --json) echo "$result";;
    *) say '来源  类型  命名空间  名称  状态 (Missing=缺失, Present=存在)' 'Source  Kind  Namespace  Name  Status'
       jq -r --arg filter "${1:-}" '.[]|select(
       if $filter=="--system" then .source=="KUEUE" elif $filter=="--lab" then .source=="PREREQUISITE" or .source=="EXERCISE" or .source=="CONTROLLER"
       elif $filter=="--crds" then .kind=="CustomResourceDefinition" else true end)
       |[.source,.kind,.ns,.name,.state]|@tsv' <<<"$result";;
  esac
}
compatible(){
  local images
  images=$(k get deploy "$deploy" -n "$sys" --ignore-not-found -o jsonpath='{.spec.template.spec.containers[*].image}')
  if [[ -n $images && " ${images//@/ } " != *":$version "* ]]; then
    say "版本冲突 $images" "Version conflict $images"; return 1
  fi
}
install(){
  exec 9>install.lock
  flock -n 9 || { say '安装正在执行' 'Installation in progress'; exit 1; }
  exec > >(tee -a "$log") 2>&1
  echo "$1" > last
  trap 'say "安装失败，查看 $log，修复后运行 lab retry" "Failed. Inspect $log then run lab retry"' ERR
  say "检查双节点与目标版本 $version" "Checking both nodes and target $version"
  nodes
  say "核验清单 $url" "Verifying manifest $url"
  fetch
  local x existing
  compatible
  if [[ $1 != deps ]]; then
    if core 2>/dev/null && report --json | jq -e 'all(.[]|select(.source=="KUEUE");.state!="Missing")' >/dev/null; then say '复用现有 Kueue' 'Reusing Kueue'
    else
      echo 'kubectl apply --server-side -f manifests.yaml'
      k apply --server-side -f manifests.yaml
    fi
  fi
  say "等待控制器与 Webhook" "Waiting for controller and webhook"
  waitfor 300 controller
  waitfor 120 core
  if [[ $1 != kueue ]]; then
    for x in $(deps); do
      existing=$(k get -f "resources/$x.yaml" --ignore-not-found -o name)
      if [[ -z $existing ]]; then
        echo "kubectl apply -f resources/$x.yaml"
        k apply -f "resources/$x.yaml"
      else say "复用 $x" "Reusing $x"; fi
    done
    say '检查章节资源与队列' 'Checking chapter resources and queues'
    waitfor 60 ./check environment
  fi
  report
  say "完成 ($SECONDS 秒) 日志 $log" "Done ($SECONDS s) log $log"
}
case ${1:-help} in
  preflight)
    waitfor 180 nodes
    k version -o json | jq -e '.serverVersion | .gitVersion, ((.minor|capture("^(?<n>[0-9]+)").n|tonumber)>=35)'
    k get nodes -o wide
    if [[ ! -s before ]]; then
      k get ns,deploy,crd -A -o name > "before.$$"
      mv "before.$$" before
    fi;;
  lang) case ${2:-} in zh|en) echo "$2" > language; lang=$2;; '') :;; *) exit 2;; esac; say 简体中文 English;;
  plan)
    say '平台预置：双节点 Kubernetes。工具目录 /opt/kueue-labs' 'Platform: two Kubernetes nodes. Tools in /opt/kueue-labs'
    k get nodes
    say "目标 Kueue $version · CRD、权限、控制器、Webhook" "Target Kueue $version · CRDs, RBAC, controller, webhook"
    k get deploy -n "$sys"
    jq -r --arg l "$lang" '.[$l].plan' course.json
    say '一键 lab install 或跟随教程手动安装。详单 lab plan --full' 'Run lab install or follow manual steps. Details: lab plan --full'
    if [[ ${2:-} == --full ]]; then fetch; report --plan; fi;;
  compatible) compatible;;
  fetch) fetch;;
  verify-manifest) path=${2:?file}; [[ $path == /* ]] || path=$OLDPWD/$path; verify "$path";;
  manifest) [[ ${2:-} == list ]]; path=${3:-manifests.yaml}; [[ $path == /* ]] || path=$OLDPWD/$path
    records KUEUE "$path" desired | jq -r '.[]|[.kind,.ns,.name]|@tsv';;
  install) case ${2:-all} in all|deps|kueue) install "${2:-all}";; *) exit 2;; esac;;
  retry) install "$(cat last)";;
  logs) tail -100 "$log";;
  inventory) fetch >&2; report "${2:-}";;
  version) echo "Target $version"; k version; k get deploy "$deploy" -n "$sys" -o jsonpath='{.spec.template.spec.containers[*].image}{"\n"}';;
  status) k get nodes; k get pods -n "$sys"; k get clusterqueues,localqueues -A; k get clusterqueues -o json | jq -c '.items[]|{name:.metadata.name,resources:.spec.resourceGroups,reserved:.status.flavorsReservation,admitted:.status.flavorsUsage}'; core;;
  inspect)
    case ${2:-} in
      controller) k describe deploy "$deploy" -n "$sys";;
      webhook) k get svc,endpointslices -n "$sys"; k get mutatingwebhookconfigurations,validatingwebhookconfigurations;;
      crds) k api-resources --api-group=kueue.x-k8s.io;;
      config) k get configmaps -n "$sys" -o yaml;;
      queues) k get clusterqueues,localqueues,workloads -A -o yaml;;
      *) exit 2;;
    esac;;
  check)
    case ${2:-} in
      webhook) webhook;;
      core) core;;
      *) if waitfor 15 ./check "${2:?step}"; then say 验证通过 Passed
         else "$0" hint "$2"; exit 1; fi;;
    esac;;
  hint) jq -r --arg l "$lang" --arg s "${2:-environment}" '.[$l].hints[$s]//.[$l].plan' course.json;;
  *) say '安装与排查命令' 'Installation and diagnostics'
     echo 'lab plan [--full] | install [kueue|deps] | retry | logs | inventory [--system|--lab|--crds|--json] | status | version | inspect controller|webhook|crds|config|queues | check environment|N | hint N | lang zh|en';;
esac
