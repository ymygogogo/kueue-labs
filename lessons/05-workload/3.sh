# @action
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
# @native
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl describe workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 -o wide
# @compare
lab trace train-a-02 -n tenant-a
# @verify
lab check 3
