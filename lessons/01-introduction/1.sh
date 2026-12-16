lab nodes
kubectl get pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl get deploy kwok-controller -n kube-system -o wide
