#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp scripts/lab.sh "$tmp/lab"
cp scripts/check.sh "$tmp/check"
cp scripts/{gpu,observe}.sh "$tmp"
cp templates/version lessons/03-cluster-queue/course.json "$tmp"
chmod +x "$tmp"/{lab,check}
cd "$tmp"
export PATH="$tmp:$PATH"
cat > kubectl <<'MOCK'
#!/usr/bin/env bash
set -eu
[[ $2 == get ]] || { touch mutation; exit 2; }
case $3 in
  clusterqueue) echo '{"metadata":{"name":"tenant-a-cq"},"spec":{"namespaceSelector":{"matchLabels":{"labs.kueue.dev/tenant":"tenant-a"}},"resourceGroups":[{"flavors":[{"name":"gpu-a100","resources":[{"name":"nvidia.com/gpu","nominalQuota":"8"}]}]}]},"status":{"conditions":[{"type":"Active","status":"True"}],"flavorsUsage":[{"resources":[{"name":"nvidia.com/gpu","total":"6"}]}],"flavorsReservation":[{"resources":[{"name":"nvidia.com/gpu","total":"6"}]}]}}' | sed "s/6/${TOTAL:-6}/g";;
  pods) echo '{"items":[{"metadata":{"ownerReferences":[{"controller":true,"uid":"abc"}]},"spec":{"nodeName":"gpu-a100-01","nodeSelector":{"nvidia.com/gpu.product":"NVIDIA-A100"}},"status":{"phase":"Running"}}]}';;
  node) echo '{"metadata":{"labels":{"nvidia.com/gpu.product":"NVIDIA-A100"},"annotations":{"kwok.x-k8s.io/node":"fake"}}}' | sed "s/A100/${MODEL:-A100}/";;
  job) echo '{"metadata":{"uid":"abc","labels":{"kueue.x-k8s.io/queue-name":"default"}},"spec":{"suspend":false,"template":{"spec":{"containers":[{"resources":{"requests":{"nvidia.com/gpu":"6"}}}]}}}}';;
  workloads.kueue.x-k8s.io) echo '{"items":[{"metadata":{"ownerReferences":[{"kind":"Job","controller":true,"uid":"abc"}]},"spec":{"queueName":"default"},"status":{"admission":{"clusterQueue":"tenant-a-cq","podSetAssignments":[{"flavors":{"nvidia.com/gpu":"gpu-a100"},"resourceUsage":{"nvidia.com/gpu":"6"}}]},"conditions":[{"type":"QuotaReserved","status":"True"},{"type":"Admitted","status":"True"}]}}]}' | sed "s/abc/${OWNER:-abc}/";;
  *) exit 2;;
esac
MOCK
chmod +x kubectl
# Legacy sessions must not change terminal language.
echo zh > language
lab hint 1 | grep -F "$(jq -r '.en.hints["1"]' course.json)"
lab help | grep -F 'Installation and diagnostics'
rm language
echo sample > sample
sha256sum sample | cut -d' ' -f1 > sha256
lab verify-manifest "$tmp/sample"
echo broken > sample
if lab verify-manifest "$tmp/sample" >/dev/null 2>&1; then exit 1; fi
./check 1
./check 3
if OWNER=other ./check 3 || TOTAL=4 ./check 3 || MODEL=H100 ./check 3 || ./check 4; then exit 1; fi
test ! -f mutation
echo 'Offline assertions OK'
# The API fixture returns one object and one missing manifest.
cp sample manifests.yaml
printf 'kind: Deployment\nspec:\n  template:\n    spec:\n' > kwok.yaml
printf 'kind: Stage\nmetadata:\n  name: pod-complete\nspec:\n  selector:\n' > stage-fast.yaml
echo '[{"worker":true,"host":"worker"}]' > real.json
for file in kwok.yaml stage-fast.yaml; do
  hash=$(sha256sum "$file" | cut -d' ' -f1)
  sed -i "s/^  asset $file .*/  asset $file $hash/" gpu.sh
done
sha256sum manifests.yaml | cut -d' ' -f1 > sha256
cat >kubectl <<'MOCK'
#!/usr/bin/env bash
set -eu
if [[ $2 == get && $3 == ns ]]; then exit 0; fi
if [[ $2 == create && $3 == --dry-run=client ]] || [[ $2 == get ]]; then
  if [[ $2 == get && $* == *a100.yaml* ]]; then echo '{"kind":"List","items":[]}'; exit; fi
  echo '{"kind":"Namespace","metadata":{"name":"tenant-a"}}'
else touch mutation; exit 1; fi
MOCK
lab inventory --json | jq -e 'length==6 and .[0].state=="Present" and .[5].state=="Missing"'
lab inventory --lab | grep -w "tenant-a.*Missing"
test ! -f mutation
cat >kubectl <<'MOCK'
#!/usr/bin/env bash
set -eu
[[ $2 == get && $3 == deploy ]] || { touch mutation; exit 2; }
echo "registry.k8s.io/kueue/kueue:$TAG"
MOCK
TAG=$(cat version) lab compatible
if TAG=v0.1.0 lab compatible >/dev/null; then exit 1; fi
test ! -f mutation
echo "Inventory and version checks OK"
