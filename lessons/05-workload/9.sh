# @native
kubectl get pods -n tenant-a -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
# @compare
lab trace train-a-02 -n tenant-a
lab gpu
# @verify
lab check 9
