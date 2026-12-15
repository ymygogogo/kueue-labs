#!/usr/bin/env bash
root=/opt/kueue-labs
echo 'Preparing lab tools ...'
for _ in {1..100}; do
  if [ -f "$root/error" ]; then cat "$root/error"; break; fi
  if [ -f "$root/ready" ]; then
    echo '[ OK ] Kubernetes is ready'
    echo "KWOK v0.8.0 | Kueue $(cat "$root/version") | Run lab plan to inspect dependencies."
    echo 'Run lab install or follow the manual setup instructions.'
    break
  fi
  sleep 2
done
test -f "$root/ready" || echo 'Check cluster: kubectl get nodes'
