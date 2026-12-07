{{/*
Create the name of the service account to use
*/}}
{{- define "helmet.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "common.names.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}


{{/*
Render an array of env variables. The input can be a map or a slice.
Values can be templates using the "common.tplvalues.render" helper, but changes to scope are not processed.
Usage:
{{ include "helmet.toEnvArray" ( dict "envVars" .Values.envVars "context" $ ) }}
*/}}
{{- define "helmet.toEnvArray" -}}
{{- if kindIs "map" .envVars }}
{{- range $key, $val := .envVars }}
- name: {{ $key | quote }}
{{- if kindIs "string" $val }}
  value: {{ (include "common.tplvalues.render" (dict "value" $val "context" $.context)) | quote }}
{{- else if kindIs "map" $val }}
{{ include "common.tplvalues.render" (dict "value" (omit $val "name") "context" $.context) | indent 2 }}
{{- end -}}
{{- end -}}
{{- else if kindIs "slice" .envVars }}
{{ include "common.tplvalues.render" (dict "value" .envVars "context" $.context) }}
{{- end }}
{{- end -}}

{{/*
Render a securityContext values map without its "enabled" flag or null keys.
Newer Helm versions keep a null that overrides an imported default, so this is
what lets a chart unset a default such as runAsUser.
Usage: {{ include "helmet.securityContext" .Values.containerSecurityContext }}
*/}}
{{- define "helmet.securityContext" -}}
{{- $securityContext := dict -}}
{{- range $key, $value := omit . "enabled" -}}
{{- if not (kindIs "invalid" $value) -}}
{{- $_ := set $securityContext $key $value -}}
{{- end -}}
{{- end -}}
{{- toYaml $securityContext -}}
{{- end -}}

{{/*
Fail the render when a monitor's port names none of the ports it is scraped
through; the operator would otherwise keep no targets and scrape nothing.
Usage: {{ include "helmet.requirePortName" (dict "name" .Values.podMonitor.port "ports" .Values.ports "field" "podMonitor.port" "list" "ports") }}
*/}}
{{- define "helmet.requirePortName" -}}
{{- $names := list -}}
{{- range .ports -}}
{{- $names = append $names (toString .name) -}}
{{- end -}}
{{- if not (has (toString .name) $names) -}}
{{- fail (printf "%s %q names no port in %s" .field (toString .name) .list) -}}
{{- end -}}
{{- end -}}
