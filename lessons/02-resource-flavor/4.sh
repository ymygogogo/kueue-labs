kubectl apply -f /opt/kueue-labs/resources/nine.yaml
kubectl get workloads -n tenant-a
kubectl describe pods -n tenant-a -l job-name=nine
lab status
