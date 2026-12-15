kubectl apply -f /opt/kueue-labs/resources/train.yaml
kubectl get job train -n tenant-a -o jsonpath='{.metadata.uid}{"\n"}'
kubectl get workloads -n tenant-a -o json | jq '.items[].metadata.ownerReferences'
