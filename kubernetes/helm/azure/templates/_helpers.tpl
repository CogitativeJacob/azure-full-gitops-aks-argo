{{- define "azure.finalizer" -}}
finalizers:
  - resources-finalizer.argocd.argoproj.io
{{- end }}

{{- define "azure.syncPolicy" -}}
syncPolicy:
  automated:
    prune: true
    selfHeal: true
  syncOptions:
{{- range .syncOptions }}
    - {{ . }}
{{- end }}
{{- end }}
