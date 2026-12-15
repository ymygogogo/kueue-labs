cd /opt/kueue-labs || exit 1
lab prepare &&
kubectl apply --server-side -f controller.yaml &&
kubectl wait crd/stages.kwok.x-k8s.io --for=condition=Established --timeout=60s &&
lab check kwok &&
kubectl apply -f stages.yaml &&
lab check stages &&
kubectl apply -f nodes/ &&
lab check nodes &&
lab gpu
