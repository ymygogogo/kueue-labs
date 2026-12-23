# @expand
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
cat /opt/kueue-labs/resources/team-a-expanded.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-expanded.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
lab capture expanded
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
# @release
lab job complete train-six -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-six --timeout=90s
lab capture released
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
# @restore
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl describe clusterqueue tenant-a-cq
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
