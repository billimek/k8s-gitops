# grafana

![](https://i.imgur.com/hzBFkEE.png)

[Grafana](https://github.com/grafana/grafana) is a metrics and logging dashboard, managed by [grafana-operator](https://github.com/grafana/grafana-operator).

* [grafana/operator/](grafana/operator/) — operator HelmRelease
* [grafana/instance/](grafana/instance/) — Grafana CR, ExternalSecret, datasource and folder CRDs
* [grafana/dashboards/](grafana/dashboards/) — custom ConfigMap dashboards + GrafanaDashboard CRs without a clear app owner

Dashboards are `GrafanaDashboard` CRs. Most are co-located with their respective app. All carry `instanceSelector: {matchLabels: {dashboards: grafana}}` and `allowCrossNamespaceImport: true` when outside the `monitoring` namespace.

# prometheus-adapter

[prometheus-adapter](https://github.com/kubernetes-sigs/prometheus-adapter) exposes VictoriaMetrics metrics to the Kubernetes external metrics API (`/apis/external.metrics.k8s.io/v1beta1`). Used to serve the `probe_success` metric to HorizontalPodAutoscalers for NFS-dependent app scaling.

* [prometheus-adapter/prometheus-adapter.yaml](prometheus-adapter/prometheus-adapter.yaml)

# prometheus-rules

Various custom PrometheusRule definitions for this cluster

* [prometheus-rules/](prometheus-rules/)

# smartctl-exporter

[smartctl_exporter](https://github.com/prometheus-community/smartctl_exporter) DaemonSet exporting SMART data for every node's disks. Metrics share the `smartctl` job label with the NAS target, so the rules in `prometheus-rules/smartctl-exporter.yaml` cover both.

* [smartctl-exporter/smartctl-exporter.yaml](smartctl-exporter/smartctl-exporter.yaml)

# speedtest-exporter

![](https://i.imgur.com/avohPk6.png)

ISP speed test results collector

* [speedtest-exporter/speedtest-exporter.yaml](speedtest-exporter/speedtest-exporter.yaml)

# victoria-logs

[victoria-logs](https://docs.victoriametrics.com/victorialogs/) is a logging system; logs are shipped by `victoria-logs-collector` (vlagent) running as a DaemonSet.

* [victoria-logs/victoria-logs.yaml](victoria-logs/victoria-logs.yaml)
* [victoria-logs/collector.yaml](victoria-logs/collector.yaml)

# victoria metrics

![](https://i.imgur.com/ab4qB97.png)

VictoriaMetrics [k8s stack helm chart](https://github.com/VictoriaMetrics/helm-charts/tree/master/charts/victoria-metrics-k8s-stack) to take the place of kube-prometheus-stack helm chart & thanos for the same features/functionality but more stable and less resource intensive.

* [victoria-metrics/victoria-metrics.yaml](victoria-metrics/victoria-metrics.yaml)

# onu-exporter

[json_exporter](https://github.com/prometheus-community/json_exporter) reading optics and PLOAM state from the XGS-PON SFP+ stick running [8311 firmware](https://github.com/djGrrr/8311-was-110-firmware-builder). Its dashboard also compares ping latency and loss per hop using smokeping-prober data.

* [onu-exporter/onu-exporter.yaml](onu-exporter/onu-exporter.yaml)

# opnsense-exporter

[opnsense-exporter](https://github.com/AthennaMind/opnsense-exporter) provides comprehensive OPNsense firewall monitoring via the OPNsense API. Collects metrics for system status, firewall statistics, gateway monitoring, interfaces, and services.

* [opnsense-exporter/opnsense-exporter.yaml](opnsense-exporter/opnsense-exporter.yaml)
* Grafana Dashboard: [21113](https://grafana.com/grafana/dashboards/21113-opnsense/)

# unbound-exporter

[unbound-exporter](https://github.com/letsencrypt/unbound_exporter) provides detailed DNS metrics from Unbound resolver. Includes 60+ metrics covering queries, cache performance, DNSSEC validation, and recursion times.

**Note:** Requires custom configuration on OPNsense. See [docs/opnsense-custom-configs.md](../docs/opnsense-custom-configs.md) for setup instructions.

* [unbound-exporter/unbound-exporter.yaml](unbound-exporter/unbound-exporter.yaml)
* Grafana Dashboard: [21006](https://grafana.com/grafana/dashboards/21006-unbound)


# drm-exporter

[drm-exporter](https://github.com/home-operations/drm-exporter) exports Intel iGPU metrics (engine utilization, frequency, memory, power) as Prometheus `drm_*` series. Runs as a DaemonSet on nodes carrying the NFD `intel.feature.node.kubernetes.io/gpu-gen` label and sees the GPUs through a read-only admin-access DRA claim (the `monitoring` namespace carries the `resource.kubernetes.io/admin-access` label), so it never takes a GPU from workloads. Only `CAP_PERFMON` and a read-only `/sys` mount.

* [drm-exporter/drm-exporter.yaml](drm-exporter/drm-exporter.yaml)
* [drm-exporter/prometheusrule.yaml](drm-exporter/prometheusrule.yaml)
