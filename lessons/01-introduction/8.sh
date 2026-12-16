lab job complete train-a-01 -n tenant-a
lab check 8
lab trace train-default -n tenant-a
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
