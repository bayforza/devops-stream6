{{- define "gorev-api.fullname" -}}
{{- printf "%s" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "gorev-api.labels" -}}
app.kubernetes.io/name: gorev-api
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Values.image.tag | default .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}

{{- define "gorev-api.selectorLabels" -}}
app.kubernetes.io/name: gorev-api
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "gorev-api.dbSecretName" -}}
{{- if .Values.postgresql.enabled -}}
{{ include "gorev-api.fullname" . }}-db
{{- else -}}
{{ required "postgresql.enabled=false ise externalDatabase.existingSecret zorunlu" .Values.externalDatabase.existingSecret }}
{{- end -}}
{{- end -}}
