kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPENDED:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl describe clusterqueue tenant-a-cq
lab gpu
