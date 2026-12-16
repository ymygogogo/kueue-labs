kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
lab check 8
lab trace train-corrected -n tenant-a
lab jobs
