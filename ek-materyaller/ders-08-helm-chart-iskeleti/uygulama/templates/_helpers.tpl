{{/* Kaynak adı: release adı (en fazla 63 karakter) */}}
{{- define "uygulama.fullname" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* Seçici etiketler: kurulumdan sonra değiştirilemez, sade tut */}}
{{- define "uygulama.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/* Tüm kaynaklara eklenen etiketler */}}
{{- define "uygulama.labels" -}}
{{ include "uygulama.selectorLabels" . }}
app.kubernetes.io/version: {{ .Values.image.tag | default .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}
