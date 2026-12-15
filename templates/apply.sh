cd /opt/kueue-labs || exit 1
lab compatible &&
lab verify-manifest /opt/kueue-labs/manifests.yaml &&
kubectl apply --server-side -f manifests.yaml &&
kubectl wait -n kueue-system --for=condition=Available deployment/kueue-controller-manager --timeout=300s
kubectl -n kueue-system get pods,svc,endpointslices
kubectl get crd | grep kueue
for attempt in {1..30}; do
  if lab check core; then break; fi
  echo "Webhook ($attempt/30)"
  sleep 2
done
lab check core
