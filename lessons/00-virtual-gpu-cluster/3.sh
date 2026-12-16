kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
lab check 3
lab trace train-a-02 -n tenant-a
kubectl get pods -n tenant-a
