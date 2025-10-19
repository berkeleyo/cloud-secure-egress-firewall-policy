# OVERVIEW

This project implements a **tight, least‑privilege egress** pattern where workloads reach only **explicitly approved** external endpoints via a centralized firewall (and optionally an NVA). It avoids broad `Any` rules, favors `/32` targets, and uses deterministic routing with UDRs.