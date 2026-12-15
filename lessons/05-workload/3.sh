kubectl -n tenant-a wait --for=create pod -l batch.kubernetes.io/job-name=training --timeout=60s
kubectl -n tenant-a wait --for=condition=Ready pod -l batch.kubernetes.io/job-name=training --timeout=120s
kubectl -n tenant-a get pods -o wide
kubectl -n tenant-a logs job/training
kubectl -n tenant-a get events --sort-by=.metadata.creationTimestamp
