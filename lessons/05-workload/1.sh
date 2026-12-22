# @route
kubectl get localqueues.kueue.x-k8s.io -A -o wide
# @native
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
# @compare
lab queues
lab quota
# @verify
lab check 1
