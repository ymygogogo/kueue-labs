# @runtime
kubectl get ns kueue-system
kubectl get deploy,pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl logs -n kueue-system deploy/kueue-controller-manager --tail=10
# @crds
kubectl get crd | grep kueue.x-k8s.io
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl explain workload.spec.queueName
# @policy
kubectl get deploy kueue-controller-manager -n kueue-system -o jsonpath='{.spec.template.spec.serviceAccountName}{"\n"}'
kubectl get clusterrolebindings -o name | grep kueue
kubectl get cm kueue-manager-config -n kueue-system -o json | jq -r '.data[]'
