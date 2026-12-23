# @backend
kubectl get mutatingwebhookconfiguration kueue-mutating-webhook-configuration -o json |
  jq '.webhooks[] | select(.rules[]?.resources[]?=="jobs") | {name,service:.clientConfig.service,rules}'
kubectl get validatingwebhookconfigurations | grep kueue
kubectl get svc,endpointslices -n kueue-system
# @dry
sed '/namespace: tenant-a/d;s/suspend: true/suspend: false/' /opt/kueue-labs/resources/train-a-01.yaml |
  kubectl create -n default --dry-run=client -f - -o json | jq .spec.suspend
sed '/namespace: tenant-a/d;s/suspend: true/suspend: false/' /opt/kueue-labs/resources/train-a-01.yaml |
  kubectl create -n default --dry-run=server -f - -o json | jq .spec.suspend
kubectl get jobs -n default
# @path
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl get localqueues -A
kubectl get clusterqueues
