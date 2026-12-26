{{ if semverCompare ">= 1.15.0-0" (.Node.RuntimeData.TalosVersion | default .TalosVersion) -}}
apiVersion: v1alpha1
kind: EtcdMemberConfig
extraArgs:
  listen-metrics-urls: http://0.0.0.0:2381
  # Prevent database bloat with auto-compaction
  auto-compaction-mode: periodic
  auto-compaction-retention: "1h"
{{- else -}}
cluster:
  etcd:
    extraArgs:
      listen-metrics-urls: http://0.0.0.0:2381
      # Prevent database bloat with auto-compaction
      auto-compaction-mode: periodic
      auto-compaction-retention: "1h"
{{- end }}
