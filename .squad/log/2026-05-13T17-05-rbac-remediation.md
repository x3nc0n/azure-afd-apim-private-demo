# Session Log — RBAC Remediation (2026-05-13T17:05)

**Session:** Least-privilege RBAC remediation for GitHub Actions OIDC  
**Agent:** Childs (Network/Security)  
**Duration:** Brief (RBAC assignment changes only)  
**Result:** ✅ SUCCESS

## Summary

Removed subscription-scope Contributor role from 3 SPs on SC-OnlineLZ-00. Assigned custom RG-scoped role + RG Contributor to active SP. Unused SPs now have zero access.

**Active SP:** `github-actions-afd-apim-private-demo` (App ID: `33333333-3333-3333-3333-333333333333`)

**Custom Role:** `Resource Group Contributor - GHA` (ID: `77777777-7777-7777-7777-777777777777`)

**Deliverables:** Decision documented in `.squad/decisions/decisions.md`.
