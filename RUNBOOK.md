# RUNBOOK – Secure Egress Firewall Policy

> Minimal, deterministic egress from workloads through a centralized firewall.

## 0) Prereqs

- Hub VNet + Spoke VNets/Virtual Networks established.
- Peering in place (gateway transit if required).
- Firewall deployed with a **Firewall Policy** attached.
- Administrative roles: Network/Firewall Contributor, Reader for diagnostics.
- Placeholders replaced in scripts: `RESOURCE_GROUP_NAME`, `FIREWALL_POLICY_NAME`, `RCG_NAME`, `PARTNER_SERVICE_IP`, `PARTNER_SERVICE_PORT`.

## 1) Build

1. Create/Update **Rule Collection Group (RCG)** with a **Network Rule Collection** permitting only required `/32` + port.
2. Associate or confirm **UDR** on workload subnets:
   - `0.0.0.0/0 → VirtualAppliance <HUB_FIREWALL_IP>`
   - (Optional) Specific `/32` route to a gateway or NVA if required by partner.
3. Ensure diagnostics to Log Analytics/Storage/Event Hub.
4. Validate policy order: RCG priority lower number = higher precedence.

## 2) Validate

- From a test VM/Pod:
  - Linux: `nc -vz PARTNER_SERVICE_IP PARTNER_SERVICE_PORT`
  - Windows: `Test-NetConnection -ComputerName PARTNER_SERVICE_IP -Port PARTNER_SERVICE_PORT`
- Confirm firewall **rule hit** and absence of broad allows.
- Negative test: attempt unrelated ports/IPs → expect **deny**.

## 3) Cutover

- Apply/flip UDR on **production** subnet(s).
- Monitor metrics:
  - Connection success rate, latency, drops by rule.
  - Logs for `allow` on the intended rule, low deny volume.
- Keep a **backout window** and change ticket open.

## 4) Rollback

- Revert UDR to previous next hop or remove specific `/32` route.
- Disable new RCG or raise its priority number (lower precedence).
- Confirm service health and document findings.

## 5) Operate

- Weekly rule review; remove stale entries.
- Dashboard hits per rule; alert on denies > baseline.
- Rotate keys/identities for diagnostics export.