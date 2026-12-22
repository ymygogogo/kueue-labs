lab prepare &&
lab install kwok &&
lab install stages &&
lab install nodes &&
kubectl get nodes -L nvidia.com/gpu.product
