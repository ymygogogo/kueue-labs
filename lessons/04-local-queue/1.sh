# @selectors
kubectl get clusterqueues
kubectl get clusterqueues -o json | jq '.items[] |
  {pool:.metadata.name,selector:.spec.namespaceSelector,flavors:.spec.resourceGroups[].flavors[].name}'
# @tenants
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl get ns tenant-a tenant-b --show-labels
# @entry
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-b-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl wait -n tenant-b --for=condition=Active localqueue/default --timeout=60s
kubectl get localqueues -A -o wide
