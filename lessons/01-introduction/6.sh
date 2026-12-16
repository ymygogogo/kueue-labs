kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
lab check 6
lab trace train-a-01 -n tenant-a
lab gpu
