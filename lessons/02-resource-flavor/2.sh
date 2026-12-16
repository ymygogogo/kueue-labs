kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
lab check 2
kubectl get resourceflavor gpu-a100 -o json | jq .spec
