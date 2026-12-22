# @native
kubectl get job train-a-02 -n tenant-a -o json | jq '.spec | {suspend, selector:.template.spec.nodeSelector}'
# @verify
lab check 8
