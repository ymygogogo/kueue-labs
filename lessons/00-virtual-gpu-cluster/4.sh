kubectl delete pod full --ignore-not-found
kubectl wait pod/extra --for=condition=Ready --timeout=90s
lab gpu
