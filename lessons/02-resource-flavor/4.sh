# @action
kubectl apply -f /opt/kueue-labs/resources/team-a-dual.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
# @route
kubectl get localqueues.kueue.x-k8s.io -A -o wide
# @native
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
# @compare
lab quota
lab queues
# @verify
lab check 4
