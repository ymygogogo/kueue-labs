worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name)
kubectl label "$worker" labs.kueue.dev/accelerator=h100 --overwrite
kubectl apply -f /opt/kueue-labs/resources/probe.yaml
kubectl -n tenant-a get workloads.kueue.x-k8s.io,pods
kubectl -n tenant-a describe pods -l job-name=probe
