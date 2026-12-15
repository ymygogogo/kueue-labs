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
  while read -r dep; do kubectl apply -f "$root/resources/$dep.yaml"; done < <(jq -r '.deps[]' "$src/course.json")
else
  lab install
fi
# Verify each route before a retry can hide missing resources.
for attempt in {1..6}; do
  if bash "$d/environment/verify.sh"; then break; fi
  if ((attempt==6)); then exit 1; fi
done
before=$(kubectl get deployment -n kueue-system kueue-controller-manager -o jsonpath='{.metadata.uid}')
lab install
[[ $(kubectl get deployment -n kueue-system kueue-controller-manager -o jsonpath='{.metadata.uid}') == "$before" ]]
lab inventory --json | jq -e 'length>0 and all(.[];.state!="Missing")'
bash "$d/environment/verify.sh"
for index in $(seq 1 "$(jq '.steps|length' "$src/course.json")"); do
  f=$src/$index.sh
  n=${f##*/}
  if [[ $LAB:$n != 00:1.sh && $LAB:$n != 02:1.sh && $LAB:$n != 01:[127].sh && $LAB:$n != 01:10.sh && $LAB:$n != 05:[23].sh ]]; then
    if (cd "$root" && ./check "${n%.sh}"); then echo "Premature pass $n"; exit 1; fi
  fi
  bash -e "$f"
  if [[ $LAB:$index == 01:8 ]]; then queued=$(kubectl get job four -n tenant-a -o jsonpath="{.metadata.uid}"); fi
  if [[ $LAB:$index == 01:10 ]]; then [[ $(kubectl get job four -n tenant-a -o jsonpath="{.metadata.uid}") == "$queued" ]]; fi
  for try in {1..6}; do
    if bash "$d/${n%.sh}/verify.sh"; then break; fi
    kubectl get workloads,pods -A
    if ((try==6)); then kubectl get events -A; exit 1; fi
  done
done
# The real CNI must stay healthy after virtual node creation.
lab check environment
kubectl get pods -n kube-system -l app=kindnet -o json | jq -e '
  [.items[] | select(.spec.nodeName|startswith("klabs-"))] |
  length==2 and all(.[]; .status.phase=="Running" and
    all(.status.containerStatuses[]; .ready and .restartCount==0))'
