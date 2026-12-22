# @native
kubectl get endpointslices -n kueue-system
sed '/namespace: tenant-a/d' /opt/kueue-labs/resources/train-a-01.yaml | sed 's/suspend: true/suspend: false/' | kubectl create --dry-run=server -n default -f - -o json | jq .spec.suspend
kubectl get jobs -n default
# @verify
lab check 2
