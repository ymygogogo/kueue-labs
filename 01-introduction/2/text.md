## Follow a webhook request

Send an explicitly queued Job with suspend=false through a server dry run. Read the returned field and list Jobs.

```
kubectl get endpointslices -n kueue-system
sed '/namespace: tenant-a/d' /opt/kueue-labs/resources/train-a-01.yaml | sed 's/suspend: true/suspend: false/' | kubectl create --dry-run=server -n default -f - -o json | jq .spec.suspend
kubectl get jobs -n default
```{{exec}}

**Expected result**

> The API returns true. The dry run creates no Job.

Admission webhooks can change the request before storage. A ready endpoint alone cannot prove mutation works.

**Troubleshooting**

Check lab inspect webhook and lab check webhook.

`lab check 2`{{exec}}
