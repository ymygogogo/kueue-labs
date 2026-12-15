Create unconstrained standard. Expect only a new resource class. ClusterQueue supplies quota. A flavor alone starts no Pods.

**Troubleshooting**

Check name and nodeLabels.

**standard**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: standard
```

```
kubectl apply -f /opt/kueue-labs/resources/standard.yaml
kubectl get resourceflavor standard -o yaml
```{{exec}}

`lab check 3`{{exec}}
