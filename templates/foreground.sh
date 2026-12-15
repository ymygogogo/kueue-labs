#!/usr/bin/env bash
root=/opt/kueue-labs
echo '准备实验工具 / Preparing lab tools ...'
for _ in {1..100}; do
  if [ -f "$root/error" ]; then cat "$root/error"; break; fi
  if [ -f "$root/ready" ]; then
    lab plan
    echo 'English → lab lang en | 中文 → lab lang zh'
    break
  fi
  sleep 2
done
test -f "$root/ready" || echo '检查集群 / Check cluster: kubectl get nodes'
