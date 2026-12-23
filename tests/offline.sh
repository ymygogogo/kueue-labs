#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp scripts/lab.sh "$tmp/lab"
cp scripts/check.sh "$tmp/check"
cp scripts/{gpu,observe}.sh "$tmp"
cp templates/tools.json templates/version lessons/03-cluster-queue/course.json "$tmp"
chmod +x "$tmp"/{lab,check}
# Test the exact optional jq query rendered in the quota lesson.
sed -n '/^# @advanced$/,${ /^# @/!p; }' lessons/03-cluster-queue/2.sh > "$tmp/advanced"
test -s "$tmp/advanced"
cd "$tmp"
export PATH="$tmp:$PATH"
cat > kubectl <<'MOCK'
#!/usr/bin/env bash
set -eu
if [[ $1 == get ]]; then set -- --request-timeout=4s "$@"; fi
[[ $2 == get ]] || { touch mutation; exit 2; }
case $3 in
  clusterqueues.kueue.x-k8s.io)
    if [[ ${BROKEN:-} == 1 ]]; then exit 1; fi
    "$0" "$1" get clusterqueue | jq '{items:[.]}' ;;
  clusterqueue|-f) echo '{"kind":"ClusterQueue","metadata":{"uid":"pool","name":"tenant-a-cq"},"spec":{"namespaceSelector":{"matchLabels":{"labs.kueue.dev/tenant":"tenant-a"}},"resourceGroups":[{"coveredResources":["cpu","memory","nvidia.com/gpu"],"flavors":[{"name":"gpu-a100","resources":[{"name":"cpu","nominalQuota":"128"},{"name":"memory","nominalQuota":"1Ti"},{"name":"nvidia.com/gpu","nominalQuota":"8"}]}]}]},"status":{"conditions":[{"type":"Active","status":"True"}],"flavorsUsage":[{"name":"gpu-a100","resources":[{"name":"nvidia.com/gpu","total":"6"}]}],"flavorsReservation":[{"name":"gpu-a100","resources":[{"name":"nvidia.com/gpu","total":"6"}]}]}}' | sed "s/6/${TOTAL:-6}/g" |
    jq 'if env.COHORT then .spec.cohortName=env.COHORT else . end |
        if env.MISSING then del(.status.flavorsReservation) else . end |
        if env.WRONG then .status.flavorsUsage[0].name="gpu-h100" else . end';;
  localqueue) echo '{"spec":{"clusterQueue":"tenant-a-cq"},"status":{"conditions":[{"type":"Active","status":"True"}]}}';;
  jobs) echo '{"items":[{"metadata":{"name":"train-six","uid":"abc"}},{"metadata":{"name":"train-a-02","uid":"def"}}]}';;
  pods) if [[ $* == *controller-uid=def* ]]; then echo '{"items":[]}'; exit; fi
    echo '{"items":[{"metadata":{"ownerReferences":[{"controller":true,"uid":"abc"}]},"spec":{"nodeName":"gpu-a100-01","nodeSelector":{"nvidia.com/gpu.product":"NVIDIA-A100"}},"status":{"phase":"Running"}}]}';;
  node) echo '{"metadata":{"labels":{"nvidia.com/gpu.product":"NVIDIA-A100"},"annotations":{"kwok.x-k8s.io/node":"fake"}}}' | sed "s/A100/${MODEL:-A100}/";;
  job) if [[ $4 == train-a-02 ]]; then
      echo '{"metadata":{"uid":"def","labels":{"kueue.x-k8s.io/queue-name":"default"}},"spec":{"suspend":true,"template":{"spec":{"containers":[{"resources":{"requests":{"cpu":"8","memory":"64Gi","nvidia.com/gpu":"4"}}}]}}}}'
      exit
    fi
    echo '{"metadata":{"uid":"abc","labels":{"kueue.x-k8s.io/queue-name":"default"}},"spec":{"suspend":false,"template":{"spec":{"containers":[{"resources":{"requests":{"cpu":"12","memory":"96Gi","nvidia.com/gpu":"6"}}}]}}}}';;
  workloads.kueue.x-k8s.io) echo '{"items":[{"metadata":{"ownerReferences":[{"kind":"Job","controller":true,"uid":"abc"}]},"spec":{"queueName":"default","podSets":[{"count":1,"template":{"spec":{"containers":[{"resources":{"requests":{"cpu":"12","memory":"96Gi","nvidia.com/gpu":"6"}}}]}}}]},"status":{"admission":{"clusterQueue":"tenant-a-cq","podSetAssignments":[{"flavors":{"nvidia.com/gpu":"gpu-a100"},"resourceUsage":{"nvidia.com/gpu":"6"}}]},"conditions":[{"type":"QuotaReserved","status":"True"},{"type":"Admitted","status":"True"}]}}]}' | sed "s/abc/${OWNER:-abc}/" |
    jq '.items += [(.items[0] | .metadata.ownerReferences[0].uid="def" |
      .spec.podSets[0].template.spec.containers[0].resources.requests={cpu:"8",memory:"64Gi","nvidia.com/gpu":"4"} |
      .status={conditions:[{type:"QuotaReserved",status:"False",reason:"WaitingForQuota"}]})]';;
  *) exit 2;;
esac
MOCK
chmod +x kubectl
# Legacy sessions must not change terminal language.
echo zh > language
lab hint 1 | grep -F "$(jq -r '.en.hints["1"]' course.json)"
lab help | grep -F 'Installation and diagnostics'
rm language
source ./observe.sh
lab quota | align_rows 80 | awk 'NR==1{col=index($0,"FLAVOR")} NR==2{ok=index($0,"gpu-a100")==col} END{exit !ok}'
lab quota | align_rows 35 | grep -E '^RESERVED +6$'
echo sample > sample
sha256sum sample | cut -d' ' -f1 > sha256
lab verify-manifest "$tmp/sample"
echo broken > sample
if lab verify-manifest "$tmp/sample" >/dev/null 2>&1; then exit 1; fi
TOTAL=0 ./check 1
echo def > tenant-a-train-a-02.uid
./check 2
if OWNER=other ./check 2 || TOTAL=4 ./check 2 || MODEL=H100 ./check 2 || ./check 3 2>early; then exit 1; fi
grep -q 'Missing or stale evidence: expanded' early
echo '{"lab":"03","queue":"old"}' > .expanded.json
if ./check 3 2>stale; then exit 1; fi
grep -q 'Missing or stale evidence: expanded' stale
echo replaced > tenant-a-train-a-02.uid
if ./check 2 2>replaced; then exit 1; fi
grep -q 'original train-a-02 UID' replaced
echo def > tenant-a-train-a-02.uid
COHORT='' ./check 2
if COHORT=research ./check 2 || COHORT=shared ./check 2 || WRONG=1 ./check 2 || MISSING=1 ./check 2; then exit 1; fi
for tool in $(jq -r 'keys[]' tools.json); do lab explain "$tool" | grep -q 'kubectl '; done
if lab explain invalid 2>/dev/null || BROKEN=1 lab quota >/dev/null; then exit 1; fi
TOTAL=0 lab quota | awk 'NR==2 && $4==0 && $5==0 && $6==8{ok=1} END{exit !ok}'
MISSING=1 lab quota | awk 'NR==2 && $4=="N/A" && $5==6 && $6=="N/A"{ok=1} END{exit !ok}'
bash -eo pipefail advanced | awk 'NR==2 && $3==8 && $4==6 && $5==6 && $6==2 && $7=="N/A" && $8=="N/A"{ok=1} END{exit !ok}'
MISSING=1 bash -eo pipefail advanced | awk 'NR==2 && $4=="N/A" && $6=="N/A"{ok=1} END{exit !ok}'
mkdir resources
kubectl mock get clusterqueue >resources/team-a-clusterqueue.yaml.json
cp course.json saved
jq '.deps=["team-a-clusterqueue"]' saved >course.json
lab prerequisite team-a-clusterqueue
if COHORT=research lab prerequisite team-a-clusterqueue >/dev/null; then exit 1; fi
mv saved course.json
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
