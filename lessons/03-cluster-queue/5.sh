lab job complete six -n tenant-a
kubectl wait -n tenant-a job/six --for=condition=Complete --timeout=90s
lab status
