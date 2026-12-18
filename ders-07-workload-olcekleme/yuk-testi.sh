#!/usr/bin/env bash
# Cluster içinden gorev-api'ye yük üretir; başka bir terminalde: kubectl get hpa -n gorev -w
# Durdurmak için Ctrl+C (pod otomatik silinir).
kubectl run yuk-uretici -n gorev --rm -it --restart=Never --image=busybox:1.37 -- \
  sh -c 'echo "yük başlıyor"; while true; do wget -q -O- http://gorev-api/todos >/dev/null; done'
