# cilium

![](https://i.imgur.com/3fsHvXY.png)

Popular CNI system that also enables BGP-based cluster loadbalancer: https://github.com/cilium/cilium

* [cilium/](cilium/)

# coredns

[coredns](https://github.com/coredns/coredns) serves cluster DNS

* [coredns/coredns.yaml](coredns/coredns.yaml)

# csi-driver-nfs

[csi-driver-nfs](https://github.com/kubernetes-csi/csi-driver-nfs) allows accessing NFS shares as a CSI volume.  This is used to provide NFS-based persistent volumes for the cluster.

* [csi-driver-nfs/csi-driver-nfs.yaml](csi-driver-nfs/csi-driver-nfs.yaml)

# descheduler

Leveraging [descheduler](https://github.com/kubernetes-sigs/descheduler) to automatically evict pods that no longer satisfy their NodeAffinity constraints.  This is used to work in concert with `node-feature-discovery` such that when USB devices are moved from one node to a different node, the pods requiring the USB devices will be properly forced to reschedule to the new location

* [descheduler/descheduler.yaml](descheduler/descheduler.yaml)

# etcd maintenance

Automated maintenance tools for etcd database health and backup operations:

## etcd-defrag

[etcd-defrag](https://github.com/ahrtr/etcd-defrag) provides automated defragmentation of the etcd database to prevent bloat buildup and maintain optimal performance. Runs weekly on Sunday at 3 AM to compact the database when needed (>50% quota usage or >100MB bloat).

* [etcd/etcd-defrag/](etcd/etcd-defrag/)

## etcd-backup

[talos-backup](https://github.com/siderolabs/talos-backup) provides automated etcd snapshot backups via the Talos API. Runs every 6 hours with compression enabled, storing encrypted snapshots to S3-compatible storage (Garage). Uses Talos ServiceAccount for secure API access with the `os:etcd:backup` role. The Talos controller automatically creates and manages the secret containing the API token.

* [etcd/etcd-backup/](etcd/etcd-backup/)

# envoy-gateway

[Envoy Gateway](https://gateway.envoyproxy.io/) is the primary Gateway API controller, replacing Cilium Gateway. It manages multiple gateways for different access patterns:
- `gateway-public.yaml` - For public/internet DNS records (Cloudflare) pointing to eviljungle.com
- `gateway-internal.yaml` - For internal/local DNS records (OpnSense) pointing to 10.0.6.150

* [envoy-gateway/](envoy-gateway/)

# external-dns

[external-dns](https://github.com/kubernetes-sigs/external-dns) provides automated DNS management for Kubernetes ingresses and services with dual-provider setup for split-horizon DNS. Manages internal DNS records via OpnSense and external DNS records via Cloudflare for resilient service access.

* [external-dns/](external-dns/)

# external-secrets and 1Password connect

![](https://i.imgur.com/agGzYnK.png)

![](https://i.imgur.com/Z9h2dky.png)

Using [external-secrets](https://external-secrets.io) & [1Password connect](https://github.com/1Password/connect) to reference secrets housed in 1Password

* [external-secrets](external-secrets)

# intel GPU resource driver

Intel iGPUs are allocated through Dynamic Resource Allocation (DRA) by the [intel-resource-drivers-for-kubernetes](https://github.com/intel/intel-resource-drivers-for-kubernetes) GPU driver. `sharing.maxShares: 4` lets up to four claims share one GPU. Each claim requests `millicores` out of 1000; this limits scheduling only and is not enforced on the GPU.

Workloads do not name a node or a claim. Each pod creates its own claim from a `ResourceClaimTemplate` in the `default` namespace, which lists GPUs in order of preference and falls back to any Intel GPU:

| Template | Share | Preference | Used by |
|---|---|---|---|
| `gpu-detect` | 500 | Raptor Lake, N100, any | Frigate |
| `gpu-transcode` | 250 | Raptor Lake, N100, any | Plex, Silo, silo-transcode, stash |

Pods stay where they are scheduled; they do not move back to a preferred node until restarted. stash is managed outside this repo and uses the same template.

* [intel-gpu-resource-driver/intel-gpu-resource-driver.yaml](intel-gpu-resource-driver/intel-gpu-resource-driver.yaml)
* [intel-gpu-resource-driver/resourceclaimtemplates.yaml](intel-gpu-resource-driver/resourceclaimtemplates.yaml)

# nfs-scalers

Native Kubernetes [HorizontalPodAutoscalers](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/) that scale NFS-dependent apps to 0 replicas when the NAS (`nas.home:2049`) is unavailable. Uses `minReplicas: 0` (the `HPAScaleToZero` feature, beta and enabled by default since Kubernetes 1.38) and [prometheus-adapter](../monitoring/prometheus-adapter/) to expose the `probe_success` blackbox metric to the HPA external metrics API.

* [nfs-scalers/resourceset-nfs-scalers.yaml](nfs-scalers/resourceset-nfs-scalers.yaml)

# kopia

![](https://i.imgur.com/36Jh5uq.png)

[kopia](https://github.com/kopia/kopia) is a backup repository server with web UI that provides a central backup storage location. Provides browse/manual-restore access to the same NFS-backed Kopia repository that `kopiur` (below) drives.

* [kopia/](kopia/)

# kopiur

[kopiur](https://github.com/home-operations/kopiur) is a Kopia-native Kubernetes backup operator. It drives scheduled PVC backups (`SnapshotPolicy`/`SnapshotSchedule`) and bootstrap restores (`Restore`) for every application via a `ClusterRepository` pointed at the NFS-backed Kopia repository, using the same flat-dir, ResourceSet-driven pattern used throughout this repo.

* [kopiur/](kopiur/)

# metrics-server

[metrics-server](https://github.com/kubernetes-sigs/metrics-server) provides cluster-level metrics for things like `kubectl top nodes`, etc

* [metric-server/metric-server.yaml](metric-server/metric-server.yaml)

# node-feature-discovery

Using the USB feature of [node-feature-discovery](https://github.com/kubernetes-sigs/node-feature-discovery) to dynamically label nodes that contain specific USB devices we care about

* [node-feature-discovery](node-feature-discovery/)

# generic-device-plugin

Using [generic-device-plugin](https://github.com/squat/generic-device-plugin) to dynamically create resources for USB devices we care about

* [generic-device-plugin/generic-device-plugin.yaml](generic-device-plugin/generic-device-plugin.yaml)

# snapshot-controller

[snapshot-controller](https://github.com/kubernetes-csi/external-snapshotter): Sidecar container that watches Kubernetes Snapshot CRD objects and triggers CreateSnapshot/DeleteSnapshot against a CSI endpoint. Used in conjunction with kopiur.

* [snapshot-controller/snapshot-controller.yaml](snapshot-controller/snapshot-controller.yaml)

# spegel

[spegel](https://github.com/spegel-org/spegel): Makes managing and caching docker images much better!

* [spegel/spegel.yaml](spegel/spegel.yaml)

# tailscale operator

[Put things in kubernets on your tailnet!](https://tailscale.com/kb/1236/kubernetes-operator)

* [tailscale/tailscale-operator.yaml](tailscale/tailscale-operator.yaml)
* [tailscale/connector.yaml](tailscale/connector.yaml) - app connector (2 replicas) for `*.eviljungle.com` and the `10.0.6.0/24` gateway subnet

The infrastructure subnet `10.0.7.0/24` (NAS, Proxmox, `*.home` DNS) is advertised by OPNsense, so it stays reachable remotely when the cluster is down. The tailnet policy lives in [billimek/tailscale-infra](https://github.com/billimek/tailscale-infra).