# @action
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
# @request
kubectl get job train-a-01 -n tenant-a -o json |
  jq '{suspend:.spec.suspend,requests:.spec.template.spec.containers[].resources.requests}'
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -n tenant-a -o wide
# @budget
kubectl describe localqueue.kueue.x-k8s.io default -n tenant-a
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
# @native
node=$(kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-01 \
  -o jsonpath='{.items[*].spec.nodeName}')
if [[ -n $node ]]; then
  kubectl describe node "$node" | sed -n '/Allocated resources:/,/Events:/p'
fi
# @compare
lab jobs
lab quota
lab gpu
# @verify
lab check 2
