# Kueue Hands-on Labs

<p align="center"><a href="./README.zh-CN.md">中文</a> | <strong>English</strong></p>

> Practice Kueue admission, queueing and quota management with 64 simulated GPUs in your browser. Each standalone lab takes 20–30 minutes. Killercoda provides the cluster.

[Browse all labs on Killercoda](https://killercoda.com/kueue)

Select a lesson to open it in English. Choose your language before starting. Each language uses a separate cluster and tracks progress independently. Terminal messages stay in English.

| Lab | What you’ll test |
|---|---|
| [00 Quick Start](https://killercoda.com/kueue/scenario/00-virtual-gpu-cluster) | Queue A waits while B starts. Release quota and prove the original Job resumes. |
| [01 Architecture & Installation](https://killercoda.com/kueue/scenario/01-introduction) | Submit unlabeled Jobs with and without a default queue. Inspect the webhook and controller. |
| [02 ResourceFlavor](https://killercoda.com/kueue/scenario/02-resource-flavor) | Compare A100, H100 and unavailable V100. Diagnose an admitted nine-GPU Pod. |
| [03 ClusterQueue](https://killercoda.com/kueue/scenario/03-cluster-queue) | Submit six- and four-GPU Jobs, expand from 8 to 16 and restore the budget after the first Job finishes. |
| [04 LocalQueue](https://killercoda.com/kueue/scenario/04-local-queue) | Route two default queues, break tenant membership and recover the same Job. |
| [05 Job & Workload](https://killercoda.com/kueue/scenario/05-workload) | Follow one UID from submission to quota reservation, admission, binding and release. |

Planned labs 06–12 cover quota release, Cohorts, borrowing and lending limits, priorities, FIFO, preemption and Fair Sharing. Labs 13–18 will cover group admission, AdmissionCheck, TAS, MultiKueue, metrics and troubleshooting. The virtual nodes carry zone and rack labels. Cross-rack placement still needs testing. MultiKueue requires separate API servers. We plan to evaluate multiple Kind clusters and label configuration-only exercises if the online environment lacks capacity.

## Learning path

Follow 00 → 05 using the same topology, tenant names and Job conventions. Each scenario starts a new cluster and installs its prerequisites on request. Repeating setup within a cluster reuses matching objects, reports conflicting settings and preserves exercise progress.

## Investigate without lab

Investigate real tasks with kubectl across 21 exercise pages. Shortcuts are optional. Try these queries on page 2 of lab 00. Check your context and adapt names to your cluster.

```bash
kubectl config current-context
kubectl get localqueues.kueue.x-k8s.io -A -o wide
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
kubectl describe workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -o wide
```

Follow the queue, match the GPU Flavor and compare reservation with admission. Match the Job UID to its Workload and read the QuotaReserved reason. If a Pod exists, check PodScheduled and node assignment. Workload counts, GPU requests and physical utilization answer different questions.

`lab explain quota` documents field sources, `lab explain trace` covers ownership and `lab explain complete` describes simulated writes. These help commands read local text only. In `lab quota`, N/A means unreported and FREE is nominal quota minus reservation.

## Architecture

Each lab starts with two real kubeadm nodes. Preflight records their UIDs, capacities and hostnames. The KWOK v0.8.0 and Kueue v0.21.1 controllers run on the real worker. Use a disposable Kubernetes 1.35+ cluster. Check CI for tested combinations.

```mermaid
flowchart LR
  J[Job] --> K[Kueue]
  K --> W[Workload admission]
  W --> C[Job controller]
  C --> P[Pod]
  P --> S[kube-scheduler]
  S --> V[4 A100 + 4 H100 virtual nodes]
  V --> Q[KWOK Stages]
  Q -->|Pod status| C
```

- `scripts/render-nodes.sh` generates four A100 and four H100 nodes across two zones and four racks. Each advertises 128 CPUs, 1 TiB of memory and eight simulated GPUs.
- KWOK manages only nodes annotated with `kwok.x-k8s.io/node=fake`. Lab Pods use selectors and tolerations for the virtual nodes’ NoSchedule taint. DaemonSets with broad tolerations can also appear there. The Stages omit virtual InternalIP addresses to keep Kind from routing traffic to simulated addresses. Other CNIs need separate testing.
- Kueue and Kubernetes handle admission, binding and quota release. KWOK simulates Pod status. Virtual nodes run no containers or CUDA code. After checking the Job UID, Pod ownership and node, `lab job complete train-a-01 -n tenant-a` changes a label to trigger the pod-complete Stage. Use this only in the lab.
- Run `lab nodes` for topology, `lab jobs` for tasks and `lab queues` for queues. `lab gpu` sums GPU requests from bound, unfinished Pods. It cannot measure hardware utilization or Kueue reservations.

## Getting started

The background script stages the CLI, manifests and lesson resources in `/opt/kueue-labs` and records the initial object names. You choose when to install KWOK and Kueue. The labs use Bash, kubectl, jq, curl, flock, tar, base64 and sha256sum.

1. Run `lab plan --full` to download and verify manifests and list missing objects without changing the cluster.
2. Run `lab install` or follow the manual steps. You can switch to guided installation partway through. To install individual components, run `lab install kwok`, `lab install stages`, `lab install nodes`, `lab install kueue` and `lab install deps` in order. Check `lab version` before resolving version conflicts.
3. Use `lab inventory --system` for system objects, `--crds` for CRDs, `--lab` for prerequisites and tenant jobs, or `--json` for structured output. Source labels use manifests, queue labels and owner references. They cannot identify the operator. Run `lab status` for health and quotas or `lab inspect controller|config|crds|webhook|queues` with one subcommand.
4. Select **CHECK** once per page. Use `lab hint 1` and `lab check 1` for diagnostics. Observation pages check current state only. Wait for `lab capture` to record transient states before continuing.
5. If installation fails, read `lab logs` or `/var/log/kueue-labs/install.log`. Fix the cause and run `lab retry` to repeat the last guided installation. For manual steps, rerun the failed command.

## Build and test

Use Linux, Bash 5, GNU tar, Make, jq, Mike Farah yq v4 and ShellCheck. Building requires no cluster access.

```bash
make test
make build LAB=02
make new ID=06 SLUG=resource-quota
```

- `make build` generates English and Chinese (`-zh`) scenarios in `dist/`. Both share commands, YAML and checks.
- `make test` validates generated files and runs offline tests. Local runs report a skip if ShellCheck is missing. CI requires it. Add both translations, exercise commands, assertions and CI matrix entries for each new lab.
- `scripts/release.sh` checks the Kueue manifest against the GitHub Releases SHA-256 digest and embeds the digest in the bundle. Development bundles without a digest query GitHub on first download. Rate limits or missing digests block installation. When changing `templates/version`, remove the old `templates/sha256` and verify the new release.
- CI uses disposable two-node Kind clusters with dedicated kubeconfigs on GitHub-hosted Linux runners. It tests both installation paths, repeats installation and runs each exercise and check. These tests need Docker and network access. Select **Run workflow** to test without publishing. Check Killercoda rendering separately.

## Publishing

1. Push the source to `main` and allow Actions to write to the release branch. After validation and all 12 Kind tests pass, the workflow publishes the tested files to `killercoda`. Preserve history and avoid force pushes.
2. Follow [Creator Get Started](https://killercoda.com/creators/get-started). Set the repository and branch to the full GitHub repository name and `killercoda`. Add the read-only deploy key in GitHub. Under **Settings → Webhooks**, enter the payload URL and secret, choose `application/json` and push events, and enable the webhook. Keep the secret in platform settings.
3. Verify webhook delivery, Creator sync and lab URLs. In fresh sessions, check the initial cluster, both install paths, language links, clickable commands, failing and passing checks, logs and duration.
4. To roll back, revert the change on `main`, let CI republish and verify the sync.

[KWOK](https://kwok.sigs.k8s.io/) · [Creator documentation](https://killercoda.com/creators) · [Scenario examples](https://github.com/killercoda/scenario-examples) · [Kueue installation](https://kueue.sigs.k8s.io/docs/getting-started/installation/) · [Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/)
