# Monitoring — WS11

Dashboards, alert rules, saved queries and Application Insights configuration
(PLAN.md section 14).

| Path | Contents |
|---|---|
| [dashboards/](dashboards/) | Azure dashboard definitions |
| [alerts/](alerts/) | Alert rules and action groups |
| [queries/](queries/) | Saved KQL queries, grouped by workload |
| [application-insights/](application-insights/) | Availability tests, sampling, instrumentation config |

The Azure resources — workspace, Application Insights, action groups — are
deployed from [../infrastructure/modules/monitoring/](../infrastructure/modules/monitoring/).
The configuration that runs on top of them lives here, in version control,
because a dashboard built by hand in the portal is lost the first time someone
rebuilds the environment.

## Coverage (OBS-002)

PLAN.md section 14 requires monitoring of infrastructure, the database,
application performance, APIs, ADF pipelines and AI workloads — in **both**
environments (OBS-005).

| Workload | Signals that matter |
|---|---|
| Azure SQL Database | vCore/DTU utilization, blocking, deadlocks, failed connections, query duration, storage growth |
| ERP application | Request rate, latency distribution, error rate, dependency failures |
| Data Factory | Pipeline outcome, duration against its window, rows read and written, retry counts |
| Data quality | Failed checks, by rule |
| APIs | Latency percentiles, error rate, throttling, per-consumer usage |
| AI platform | Retrieval latency, result counts, token usage and cost, audit volume |
| Security | Failed authentications, VPN connections, Key Vault access, policy violations |
| Cost | Spend by tag, against budget (NFR-004) |

## Alert rules (OBS-004)

**Alert on symptoms, not causes.** "The nightly load did not finish by 06:00"
is actionable by whoever is on call. "CPU above 80%" is not — it is sometimes
normal, and when it is not, the load alert fires anyway.

**Every alert names its runbook.** An alert with no documented response is a
notification, and notifications get muted. Link to
[../docs/runbooks/](../docs/runbooks/).

**Alert on the absence of success.** A pipeline that fails raises an error; a
pipeline that never ran raises nothing. Freshness checks catch the second case,
which is the one that goes unnoticed for days.

**Severity means something.** Reserve the highest for things that wake
someone, and keep the count low enough that it stays credible.

## Signals specific to this project

- **Zero data loss and a 30-minute RTO** (HA-001, HA-002) cannot be asserted
  without monitoring failover events and **measuring** actual recovery time
  when one occurs. A target nobody measures is a hope.
- **Development refresh** (DEV-007) — every refresh, its outcome, and its
  masking gate result. A refresh that aborted at the gate is a security event
  worth a look, not just a failed job.
- **Cross-border controls** (DEV-005) — alert on any attempt to reach
  Production from Development identities or address ranges.
- **AI retrieval audit** (AI-007) — volume, and anomalies in what is retrieved
  and by whom. These records contain ERP content and are classified
  accordingly.

## Retention (OBS-006)

Retention periods and alert thresholds are **TBD (OD14)**. Log Analytics
ingestion and retention are a real recurring cost and belong in the OD15
budget — decide them together rather than discovering the bill.
