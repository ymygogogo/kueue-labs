kubectl apply -f /opt/kueue-labs/resources/train-large.yaml
lab check 9
lab trace train-large -n tenant-a
kubectl describe pods -n tenant-a -l job-name=train-large | tail -6
lab gpu
