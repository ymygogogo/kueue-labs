# @action
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
# @native
kubectl get localqueues -A
# @verify
lab check 2
