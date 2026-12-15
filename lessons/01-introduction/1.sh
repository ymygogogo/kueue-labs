lab nodes
kubectl get pods -n kueue-system -o wide
kubectl -n kueue-system get deploy,sa,configmaps,svc,endpointslices -o wide
kubectl -n kueue-system logs deploy/kueue-controller-manager --tail=12
lab check webhook
