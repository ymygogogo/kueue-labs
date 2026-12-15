Inspect the plan first. **Missing** means an object needs to be created. **Present** only confirms it exists.

Choose **one** installation path.

- **A · Guided** — Install KWOK, the virtual nodes, Kueue and the prerequisites, then skip to C.
- **B · Manual** — Install KWOK and its Stages, then create the nodes. Download Kueue, verify SHA-256 and review the object counts. Apply the manifest and any chapter resources in order.

CRDs register APIs. RBAC grants the controller access. The Deployment runs the controller and a Service routes webhook requests.

**C · Verify** — Expect an available controller, a ready webhook and active queues where configured. If CHECK fails, inspect the endpoints with `lab inspect webhook` and retry after reconciliation.
