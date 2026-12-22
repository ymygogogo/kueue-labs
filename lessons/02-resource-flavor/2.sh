# @action
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
# @native
kubectl get resourceflavor gpu-a100 -o json | jq .spec
# @verify
lab check 2
