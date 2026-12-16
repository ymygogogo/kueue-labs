Inspect the plan first. **Missing** means an object needs to be created. **Present** only confirms it exists.

Choose **one** installation path.

- **A · Guided** — Install KWOK, the virtual nodes, Kueue and the prerequisites, then skip to C.
- **B · Manual** — Install KWOK and its Stages, then create the nodes. Download Kueue, verify SHA-256 and review the object counts. Apply the manifest and any chapter resources in order.

CRDs register APIs. RBAC grants the controller access. The Deployment runs the controller and a Service routes webhook requests.

**C · Verify** — Expect an available controller, a ready webhook and active queues where configured. If CHECK fails, inspect the endpoints with `lab inspect webhook` and retry after reconciliation.
`lab plan --full`{{exec}}

## A · Guided install

`lab install`{{exec}}

## B · Manual install

```
lab prepare &&
lab install kwok &&
lab install stages &&
lab install nodes &&
lab gpu
```{{exec}}

```
cd /opt/kueue-labs || exit 1
curl -fL --retry 2 --max-time 45 "https://github.com/kubernetes-sigs/kueue/releases/download/v0.21.1/manifests.yaml" -o manual.yaml &&
lab verify-manifest /opt/kueue-labs/manual.yaml &&
grep '^kind:' manual.yaml | sort | uniq -c &&
mv manual.yaml manifests.yaml
```{{exec}}

```
lab compatible &&
lab install kueue &&
lab check core
```{{exec}}

**Namespace · tenant-a**

`cat /opt/kueue-labs/resources/tenant-a.yaml`{{exec}}

`lab prerequisite tenant-a`{{exec}}

**Namespace · tenant-b**

`cat /opt/kueue-labs/resources/tenant-b.yaml`{{exec}}

`lab prerequisite tenant-b`{{exec}}

**ResourceFlavor · gpu-a100**

`cat /opt/kueue-labs/resources/gpu-a100.yaml`{{exec}}

`lab prerequisite gpu-a100`{{exec}}

**ClusterQueue · tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}

`lab prerequisite team-a-clusterqueue`{{exec}}

**ClusterQueue · tenant-b-cq**

`cat /opt/kueue-labs/resources/team-b-clusterqueue.yaml`{{exec}}

`lab prerequisite team-b-clusterqueue`{{exec}}

**LocalQueue · default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}

`lab prerequisite team-a-localqueue`{{exec}}

**LocalQueue · default**

`cat /opt/kueue-labs/resources/team-b-localqueue.yaml`{{exec}}

`lab prerequisite team-b-localqueue`{{exec}}

## C · Verify

```
lab inventory
lab status
lab check environment
```{{exec}}
