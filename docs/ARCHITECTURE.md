# ARCHITECTURE

- **Topology**: Hub‑and‑spoke. Workloads in spokes send all Internet traffic to a hub firewall using a **UDR** default route.
- **Firewall Policy**: Organized with **Rule Collection Groups (RCGs)**. Network Rule Collections permit only needed destinations (`PARTNER_SERVICE_IP/32:PARTNER_SERVICE_PORT (e.g., 203.0.113.10:443)`).
- **Diagnostics**: All flows logged; rule hits exported to a SIEM pipeline.
- **Routing**: Optional `/32` route to a VPN/Virtual Network Gateway/NVA for partner paths.
- **Zero Trust Egress**: Deny by default, small allowlist, reviewed frequently.