kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}{"\n"}'
kubectl get workloads -n tenant-a -o custom-columns=NAME:.metadata.name,OWNER:.metadata.ownerReferences[0].uid
