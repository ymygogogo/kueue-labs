# @action
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
# @route
kubectl get localqueues.kueue.x-k8s.io -A -o wide
# @native
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
# @compare
lab queues
lab quota
# @verify
lab check 4
