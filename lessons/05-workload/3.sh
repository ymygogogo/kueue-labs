kubectl -n tenant-a get pods -o wide
kubectl -n tenant-a logs job/training
kubectl -n tenant-a get events --sort-by=.metadata.creationTimestamp
