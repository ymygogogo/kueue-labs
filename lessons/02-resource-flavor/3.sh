# @action
kubectl apply -f /opt/kueue-labs/resources/gpu-h100.yaml
# @native
kubectl get resourceflavor gpu-h100 -o json | jq .spec
# @verify
lab check 3
