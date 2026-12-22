# @action
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
# @native
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
# @compare
lab quota
lab jobs
# @verify
lab check 8
