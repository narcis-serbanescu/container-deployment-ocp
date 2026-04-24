{{/*
Expand the name of the chart.
*/}}
{{- define "transact.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
used to convert the memory to an integer.
*/}}
{{- define "calcXmx" -}}
{{ print . | replace "G" "" | int }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "transact.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 59 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 59 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 59 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "transact.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
DSF base URL derived from namespace and cluster domain.
*/}}
{{- define "transact.dsfBaseUrl" -}}
{{- printf "https://%s.%s" .Release.Namespace .Values.cluster.domain }}
{{- end }}

{{/*
Selector labels.
*/}}
{{- define "app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "transact.name" . }}{{ "-app" }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "web.selectorLabels" -}}
app.kubernetes.io/name: {{ include "transact.name" . }}{{ "-web" }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "api.selectorLabels" -}}
app.kubernetes.io/name: {{ include "transact.name" . }}{{ "-api" }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "batch.selectorLabels" -}}
app.kubernetes.io/name: {{ include "transact.name" . }}{{ "-batch" }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "app.image"}}
{{- if .Values.image.registry }}
{{- .Values.image.registry | trimSuffix "/" }}{{ "/" }}
{{- end }}
{{- .Values.image.app.repository }}{{ ":" }}
{{- default .Values.appVersion }}{{ "" }}
{{- .Values.image.app.tag }}
{{- end }}

{{- define "web.image"}}
{{- if .Values.image.registry }}
{{- .Values.image.registry | trimSuffix "/" }}{{ "/" }}
{{- end }}
{{- .Values.image.web.repository }}{{ ":" }}
{{- default .Values.appVersion }}{{ "" }}
{{- .Values.image.web.tag }}
{{- end }}

{{- define "api.image"}}
{{- if .Values.image.registry }}
{{- .Values.image.registry | trimSuffix "/" }}{{ "/" }}
{{- end }}
{{- .Values.image.api.repository }}{{ ":" }}
{{- default .Values.appVersion }}{{ "" }}
{{- .Values.image.api.tag }}
{{- end }}

{{- define "batch.image"}}
{{- if .Values.image.registry }}
{{- .Values.image.registry | trimSuffix "/" }}{{ "/" }}
{{- end }}
{{- .Values.image.batch.repository }}{{ ":" }}
{{- default .Values.appVersion }}{{ "" }}
{{- .Values.image.batch.tag }}
{{- end }}

{{/*
Database connection string based on DB Type
*/}}
{{- define "database.connectionstring" }}
{{- if eq .Values.database.type "AzureSQL" }}
{{- "jdbc:sqlserver://" }}
{{- .Values.database.host }}{{ ":" }}{{ .Values.database.port | default 1433 }}{{ ";" }}
{{- "databaseName=" }}{{ .Values.database.database | default "transact" -}}{{ ";" }}
{{- "integratedSecurity=false" }}
{{- end }}
{{- if eq .Values.database.type "NuoDB" }}
{{- "jdbc:com.nuodb://" }}
{{- .Values.database.host }}{{ ":" }}{{ .Values.database.port | default 48004 }}{{ "/" }}
{{- .Values.database.database | default "transact" -}}{{ "?" }}
{{- "SCHEMA=USER" }}
{{- end }}
{{- if eq .Values.database.type "Oracle" }}
{{- "jdbc:oracle:thin:@" }}
{{- .Values.database.host }}{{ ":" }}{{ .Values.database.port | default 1521 }}{{ "/" }}
{{- .Values.database.database | default "transact" -}}{{ "" }}
{{- end }}
{{- end }}

{{/*
Active MQ connection string
*/}}
{{- define "mq.connectionstring" }}{{ .Values.mq.connectionstring }}{{- end }}

{{/*
JAVA_OPTS for UXPB
*/}}
{{- define "java.opts.app" }}
{{- "--add-opens=java.xml/javax.xml.parsers=ALL-UNNAMED -Dcom.temenos.iris.connector.name=directconnector" | indent 1 }}
{{- "-DDSF_CAPABILITY_DSF_TRANSACT_URL=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}{{ "/dsf-transact" }}
{{- "-DDSF_CAPABILITY_IRF_EXT_URL=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}{{ "/irf-extension-api" }}
{{- "-DDSF_CAPABILITY_IRF_PROVIDER_URL=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}{{ "/irf-provider-container" }}
{{- "-DDSF_CAPABILITY_IRF_RP_URL=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}{{ "/irf-rp-services" }}
{{- "-Dtemn.tbserver.service.base.path=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}{{ "/tb-server" }}
{{- "-Ddsf.package.configService.twb.description= -Ddsf.package.configService.twb.groupIdPrefix=com.temenos.dsf.workbench -Ddsf.package.configService.twb.types='profile,swagger,profilefragment'" | indent 1 }}
{{- "-Ddsfconfig.dsfFile.com.temenos.*=/shares/tafjud/ds/dsf.db" | indent 1 }}
{{- "-Ddsf.catalogService.host=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}
{{- "-Ddsf.iris18.host=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}{{ "/dsf-iris" }}
{{- "-Ddsf.package.extensionRegistration.t24data.api=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}{{ "/dsf-transact/api/v1.0.0/packager/t24data/extensionRegistration" }}
{{- "-Djavax.net.ssl.trustStore=/srv/Temenos/cacerts -Djavax.net.ssl.trustStorePassword=password" | indent 1 }}
{{- "-Dcom.temenos.te.api.helpTextLocation=/opt/HELP.TEXT/HelpText/" | indent 1 }}
{{- "-Dcom.temenos.iris.connector.name.irf-provider-container=directconnector" | indent 1 }}
{{- if eq .Values.database.type "AzureSQL" }}
{{- if not .Values.deployTE.enabled }}
{{- "-Dresource.server.options.tenant.jdbc.url.1='" | indent 1 }}
{{- "jdbc:sqlserver://" }}
{{- .Values.database.host }}{{ ":" }}{{ .Values.database.port | default 1433 }}{{ ";" }}
{{- "databaseName=" }}{{ .Values.database.database | default "transact" -}}{{ ";" }}
{{- "integratedSecurity=false'" }}
{{- "-Dresource.server.options.tenant.jdbc.username.1=" | indent 1 }}
{{- .Values.database.user }}
{{- "-Dresource.server.options.tenant.jdbc.password.1=" | indent 1 }}
{{- .Values.database.encryptedPassword }}
{{- end }}
{{- if .Values.deployTE.enabled }}
{{- "-Dtemn.config.service.base.pathurl=" | indent 1 }}
{{- .Values.genConfURL }}{{ "api" }}
{{- "-Dcom.temenos.te.api.helpTextLocation=" | indent 1 }}
{{- .Values.deployTE.TB_HELPTEXT_LOCATION }}
{{- "-Dconf.ms.url.host.groupIdPrefix= " | indent 1 }}
{{- "-Dcom.temenos.te.api.enableJWTtokenFilter=true" | indent 1 }}
{{- end }}
{{- end }}
{{- if eq .Values.temnmonitor.enabled true }}
{{- "-Dtemn.meter.exporter.host=" | indent 1 }}
{{- .Values.meter.host }}
{{- "-Dtemn.meter.exporter.port=" | indent 1 }}
{{- .Values.meter.port }}
{{- "-Dtemn.meter.enable.jmx=" | indent 1 }}
{{- .Values.meter.jmx }}
{{- "-Dtemn.meter.disabled=false" | indent 1 }}
{{- "-Dtemn.tracer.host=" | indent 1 }}
{{- .Values.tracer.host }}
{{- "-Dtemn.tracer.port=" | indent 1 }}
{{- .Values.tracer.port }}
{{- "-Dtemn.tracer.runtime=" | indent 1 }}
{{- .Values.tracer.runtime }}
{{- "-Dtemn.tracer.disabled=false" | indent 1 }}
{{- else }}
{{- "-Dtemn.tafj.runtime.enable.jbc.meter=false -Dtemn.tafj.runtime.enable.tafj.meter=false" | indent 1 }}
{{- "-Dtemn.tafj.runtime.enable.jbc.tracer=false -Dtemn.tafj.runtime.enable.tafj.tracer=false" | indent 1 }}
{{- end }}
{{- "-Dtemn.msf.metering.TRANSACT.scheduler.host=" | indent 1 }}{{ include "transact.dsfBaseUrl" . }}
{{- .Values.domainname }}{{ "/irf-provider-container/" }}
{{- "-Dtemn.config.service.base.pathurl=https://" | indent 1 }}
{{- "genericconfigapp" }}{{ .Values.config.rgname }}{{ ".azurewebsites.net/api/" }}
{{- "-Dconf.ms.url.host.groupIdPrefix= " | indent 1 }}
{{- "-Denable.uxpb.extension.function=true " | indent 1 }}
{{- "-Xms4G -Xmx" | indent 1 }}{{ sub ( include "calcXmx" (.Values.limits.app.memory)) 3 }}{{ "G" }}{{ "-XX:MaxMetaspaceSize=3G" | indent 1 }}
{{- "-Dtemn.msf.stream.vendor.outbox=kafka" | indent 1 }}
{{- "-Dclass.outbox.dao=com.temenos.inboxoutbox.data.sql.OutboxDaoImpl" | indent 1 }}
{{- "-Dtemn.outbox.events.delivery.direct=true" | indent 1 }}
{{- "-Dtemn.msf.ingest.is.cloud.event=true" | indent 1 }}
{{- "-Dtemn.msf.stream.kafka.bootstrap.servers=" | indent 1 }}{{ .Values.kafka.bootstrapServers }}
{{- end }}

{{/*
JAVA_OPTS for API POD
*/}}
{{- define "java.opts.api" }}
{{- if .Values.transactinfinity.enabled }}
{{- "-Xms4G -Xmx" }}{{ sub ( include "calcXmx" (.Values.transactinfinity.limits.api.memory)) 3 }}{{ "G" }}{{ "-XX:MaxMetaspaceSize=3G" | indent 1 }}
{{- else }}
{{- "-Xms4G -Xmx" }}{{ sub ( include "calcXmx" (.Values.limits.api.memory)) 2 }}{{ "G" }}{{ "-XX:MaxMetaspaceSize=2G" | indent 1 }}
{{- end }}
{{- if eq .Values.temnmonitor.enabled true }}
{{- "-Dtemn.meter.exporter.host=" | indent 1 }}
{{- .Values.meter.host }}
{{- "-Dtemn.meter.exporter.port=" | indent 1 }}
{{- .Values.meter.port }}
{{- "-Dtemn.meter.enable.jmx=" | indent 1 }}
{{- .Values.meter.jmx }}
{{- "-Dtemn.meter.disabled=false" | indent 1 }}
{{- "-Diris.monitoring.enabled=true" | indent 1 }}
{{- "-Dtemn.tracer.host=" | indent 1 }}
{{- .Values.tracer.host }}
{{- "-Dtemn.tracer.port=" | indent 1 }}
{{- .Values.tracer.port }}
{{- "-Dtemn.tracer.runtime=" | indent 1 }}
{{- .Values.tracer.runtime }}
{{- "-Dtemn.tracer.disabled=false" | indent 1 }}
{{- "-Diris.tracing.enabled=true" | indent 1 }}
{{- end }}
{{- "-Dtemn.config.service.base.pathurl=https://" | indent 1 }}
{{- "genericconfigapp" }}{{ .Values.config.rgname }}{{ ".azurewebsites.net/api" }}
{{- "-Dconf.ms.url.host.groupIdPrefix= " | indent 1 }}
{{- "-Dtemn.virtualtable.service.base.path=https://" | indent 1 }}
{{- "msvirtualtableapp" }}{{ .Values.config.rgname }}{{ ".azurewebsites.net/api/" }}
{{- end }}

{{/*
JAVA_OPTS for WEB POD
*/}}
{{- define "java.opts.web" }}
{{- "-Djavax.net.ssl.trustStore=/srv/Temenos/cacerts -Djavax.net.ssl.trustStorePassword=password -Xms4G -Xmx" }}{{ sub ( include "calcXmx" (.Values.limits.web.memory)) 1 }}{{ "G" }}{{ "-XX:MaxMetaspaceSize=1G" | indent 1 }}
{{- if .Values.uxp.debugLogs }}
{{- "-DedgeSystemDebug=Y" | indent 1 }}
{{- "-DedgeSystemDebugFolder=$LOG_HOME/logs" | indent 1 }}
{{- end }}
{{- if .Values.deployTE.enabled }}
{{- "-Dcom.temenos.te.ui.tbServerUrl=" | indent 1 }}
{{- .Values.deployTE.TE_TB_SERVER_URL }}
{{- if .Values.keycloak.enabled }}
{{- "-Dcom.temenos.te.ui.enableOpenIdConnectFilter=Y" | indent 1 }}
{{- "-Dcom.temenos.te.ui.enableGenericAuthenticationFilter=N" | indent 1 }}
{{- end }}
{{- end }}
{{- if not .Values.deployTE.enabled }}
{{- "-Dauthfilter.options.browserSessionUidCheckEnabled=\"N\"" | indent 1 }}
{{- "-Dbrowser.options.fullExternalCommandAccess=\"Y\"" | indent 1 }}
{{- if .Values.keycloak.enabled }}
{{- "-Dbrowser.options.enableOpenIdConnectFilter=Y" | indent 1 }}
{{- end }}
{{- end }}
{{- end }}