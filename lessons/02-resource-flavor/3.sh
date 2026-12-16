kubectl apply -f /opt/kueue-labs/resources/gpu-h100.yaml
lab check 3
kubectl get resourceflavor gpu-h100 -o json | jq .spec
