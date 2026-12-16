kubectl apply -f /opt/kueue-labs/resources/train-auto.yaml
lab check 6
lab trace train-auto -n tenant-a
lab jobs
