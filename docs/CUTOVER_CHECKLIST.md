# CUTOVER CHECKLIST

- [ ] Change approved, maintenance window scheduled, comms sent.
- [ ] Scripts updated with correct placeholders.
- [ ] RCG deployed to **staging** and validated.
- [ ] UDR associated to **non‑critical** subnet for smoke tests.
- [ ] Monitoring/alerts enabled.
- [ ] Flip UDR for production subnet(s).
- [ ] Observe metrics and logs; confirm rule hits.
- [ ] Post‑change summary shared.