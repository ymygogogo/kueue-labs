# @native
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl get deploy kwok-controller -n kube-system -o wide
# @compare
lab nodes
# @verify
lab check 1
