cd /opt/kueue-labs || exit 1
curl -fsSL --retry 2 --retry-all-errors --max-time 45 "https://github.com/kubernetes-sigs/kueue/releases/download/$(cat version)/manifests.yaml" -o manual.yaml &&
lab verify-manifest /opt/kueue-labs/manual.yaml &&
grep '^kind:' manual.yaml | sort | uniq -c &&
mv manual.yaml manifests.yaml
