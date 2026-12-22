# @action
kubectl apply -f /opt/kueue-labs/resources/team-b-localqueue.yaml
# @native
kubectl get localqueues.kueue.x-k8s.io -A -o wide
# @compare
lab queues
# @verify
lab check 3
