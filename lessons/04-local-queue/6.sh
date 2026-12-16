kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
lab check 6
lab trace train-b-02 -n tenant-b
kubectl describe workloads -n tenant-b | tail -22
