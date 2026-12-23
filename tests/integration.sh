#!/usr/bin/env bash
set -euo pipefail
# Dedicated disposable runner only. Never use the host's current kubeconfig.
: "${LAB:?}" "${MODE:?}"
[[ ${GITHUB_ACTIONS:-} == true && ${RUNNER_ENVIRONMENT:-} == github-hosted ]]
tmp=$(mktemp -d)
export KUBECONFIG=$tmp/config
trap 'kind delete cluster --name klabs; rm -rf "$tmp"' EXIT
kind create cluster --name klabs --wait 180s --config=- <<'KIND'
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
KIND
[[ $(kubectl config current-context) == kind-klabs ]]
src=$(realpath lessons/"$LAB"-*)
d=$PWD/dist/${src##*/}
# Exercise both localized bundles. Their runtime files must be identical.
if [[ $MODE == manual ]]; then d=$d-zh; fi
root=/opt/kueue-labs
sudo mkdir "$root" /var/log/kueue-labs
sudo chown "$USER" "$root" /var/log/kueue-labs
sudo ln -s "$root/lab" /usr/local/bin/lab
sed '/^ln -sf/d' "$d/background.sh" | bash
lab plan --full
if lab check core; then exit 1; fi
if [[ $MODE == manual ]]; then
  bash -e templates/gpu.sh
  bash -e templates/manual.sh
  bash -e templates/apply.sh
  while read -r dep; do lab prerequisite "$dep"; done < <(jq -r '.deps[]' "$src/course.json")
else
  lab install
fi
# Verify each route before a retry can hide missing resources.
for attempt in {1..2}; do
  if bash "$d/environment/verify.sh"; then break; fi
  if ((attempt==2)); then exit 1; fi
done
identities(){
  kubectl get deployment -A -o json | jq -er '
    [.items[] | select(.metadata.name=="kwok-controller" or .metadata.name=="kueue-controller-manager") |
      .metadata.uid] | select(length==2) | sort'
  kubectl get nodes -o json | jq -er '[.items[].metadata.uid] | select(length==10) | sort'
  kubectl get stages.kwok.x-k8s.io -o json | jq -er '[.items[].metadata.uid] | select(length==5) | sort'
}
before=$(identities)
lab install
[[ $(identities) == "$before" ]]
if [[ $LAB == 00 ]]; then
  # A conflicting quota must survive a prerequisite retry unchanged.
  kubectl apply -f resources/team-a-expanded.yaml
  if lab prerequisite team-a-clusterqueue; then exit 1; fi
  kubectl get clusterqueue tenant-a-cq -o json |
    jq -e '.spec.resourceGroups[0].flavors[0].resources | any(.[];.name=="nvidia.com/gpu" and .nominalQuota=="16")'
  kubectl apply -f resources/team-a-clusterqueue.yaml
fi
lab inventory --json | jq -e 'length>0 and all(.[];.state!="Missing")'
bash "$d/environment/verify.sh"
# Run each rendered block in a new shell, like an independent click.
run_blocks(){
  awk '/^```/ {
        if ($0=="```{{exec}}") printf "(\n%s)\n",body
        body=""
        next
      } {body=body $0 "\n"}' "$1" | bash -eo pipefail
}
# Independently calculate the reported GPU rows from raw API data.
compare_quota(){
  local raw
  raw=$(kubectl get clusterqueues.kueue.x-k8s.io -o json)
  lab quota | jq -Rse --argjson raw "$raw" '
    (split("\n")[1:] | map(select(length>0) | split("\t")) | sort) as $shown |
    def gpu($rows;$model):
      first($rows[]? | select(.name==$model) | .resources[]? |
        select(.name=="nvidia.com/gpu") | .total) // "N/A";
    [$raw.items[] as $q | $q.spec.resourceGroups[].flavors[] as $f |
      $f.resources[] | select(.name=="nvidia.com/gpu") |
      .nominalQuota as $n |
      gpu($q.status.flavorsReservation;$f.name) as $held |
      [$q.metadata.name,$f.name,$n,$held,gpu($q.status.flavorsUsage;$f.name),
       (if $held=="N/A" then "N/A" else (($n|tonumber)-($held|tonumber)|tostring) end)]
    ] | sort == $shown' >/dev/null
}
for index in $(seq 1 "$(jq '.steps|length' "$src/course.json")"); do
  f=$src/$index.sh
  n=${f##*/}
  if ! jq -e --argjson i "$index" '.observe | index($i)!=null' "$src/course.json" >/dev/null; then
    if (cd "$root" && ./check "${n%.sh}"); then echo "Premature pass $n"; exit 1; fi
  fi
  run_blocks "$d/$index/text.md"
  for try in {1..2}; do
    if bash "$d/${n%.sh}/verify.sh"; then break; fi
    kubectl get workloads,pods -A
    if ((try==2)); then kubectl get events -A; exit 1; fi
  done
  compare_quota
  # A matching end state alone cannot prove a transient state was reached.
  while read -r phase; do
    record="$root/.$phase.json"
    mv "$record" "$tmp/$phase.json"
    if (cd "$root" && ./check "$index"); then echo "Missing evidence accepted: $phase"; exit 1; fi
    mv "$tmp/$phase.json" "$record"
  done < <(awk '/^lab capture /{print $3}' "$f")
done
# The real CNI must stay healthy after virtual node creation.
lab check environment
kubectl get pods -n kube-system -l app=kindnet -o json | jq -e '
  [.items[] | select(.spec.nodeName|startswith("klabs-"))] |
  length==2 and all(.[]; .status.phase=="Running" and
    all(.status.containerStatuses[]; .ready and .restartCount==0))'
