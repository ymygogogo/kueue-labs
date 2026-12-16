kubectl -n kueue-system get deploy kueue-controller-manager -o jsonpath='{.spec.template.spec.serviceAccountName}'
echo
kubectl get clusterrolebindings -o name | grep kueue
kubectl -n kueue-system get cm kueue-manager-config -o json | jq -r '.data[]' | head -30
kubectl api-resources --api-group=kueue.x-k8s.io
