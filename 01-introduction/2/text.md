## Follow a webhook request

Send an explicitly queued Job with suspend=false through a server dry run. Read the returned field and list Jobs.

**Inspect with kubectl**

```
kubectl get endpointslices -n kueue-system
sed '/namespace: tenant-a/d' /opt/kueue-labs/resources/train-a-01.yaml | sed 's/suspend: true/suspend: false/' | kubectl create --dry-run=server -n default -f - -o json | jq .spec.suspend
kubectl get jobs -n default
```{{exec}}

**Expected result**

> The API returns true. The dry run creates no Job.

Admission webhooks can change the request before storage. A ready endpoint alone cannot prove mutation works.

The input explicitly changes suspend to false. The server returns true. The endpoint alone cannot prove mutation. A Job already submitted suspended would not prove it either.

**Verify**

```
lab check 2
```{{exec}}

**Troubleshooting**

Check ready addresses with `kubectl get endpointslices -n kueue-system -o yaml`, then inspect webhook rules and selectors.
