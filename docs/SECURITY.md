# SECURITY

- **Principle of Least Privilege**: Only explicit `/32` + port(s) are allowed.
- **No Secrets in Repo**: Use Key Vaults/Secret Managers, not `.env`.
- **Change Control**: PR‑based changes, approvals, and automated checks.
- **Observability**: Log to central workspace, alert on anomaly spikes.
- **Periodic Review**: Quarterly renewal of egress requirements.