## Inspect the resumed Job

Who selected the GPU product? Read the Job template before looking at placement.

```
kubectl get job train-a-02 -n tenant-a -o json | jq '.spec | {suspend, selector:.template.spec.nodeSelector}'
```{{exec}}

**Expected result**

> suspend=false and the selector includes NVIDIA-A100.

Kueue applies the assigned flavor labels to the template as it resumes the Job.

**Troubleshooting**

Compare the template with kubectl get resourceflavor gpu-a100 -o yaml.

`lab check 8`{{exec}}
