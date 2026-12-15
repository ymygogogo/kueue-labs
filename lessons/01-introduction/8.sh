kubectl apply -f /opt/kueue-labs/resources/four.yaml
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPENDED:.spec.suspend
kubectl describe workloads -n tenant-a
kubectl get pods -n tenant-a
lab gpu
