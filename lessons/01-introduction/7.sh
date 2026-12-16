kubectl apply -f /opt/kueue-labs/resources/train-default.yaml
lab check 7
kubectl get job train-default -n tenant-a --show-labels
lab trace train-default -n tenant-a
