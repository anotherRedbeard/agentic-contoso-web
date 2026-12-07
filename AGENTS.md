# Repository instructions

- This is the .NET 10 public website, not a second CMS or infrastructure owner.
  Its companion CMS fork owns `infra/` and all shared Azure resources.
- For fork/setup/credentials/Azure/GitHub-variable tasks, read
  `docs/ONBOARDING.md` first. Use the actual fork's CMS runbook; do not assume
  sibling folder names, owners, identities or URLs.
- Local development is the default. No Azure account, GitHub variables, Node/npm,
  Docker, website database, API key or editorial password is required.
- First run the companion local CMS (port 5000), then
  `dotnet run --project ./src/Contoso.Web` (port 5100).
- `Cms__BaseUrl` overrides the CMS URL. Public requests use only the published
  Delivery API, never backoffice credentials or draft-preview access.
- Build: `dotnet build ./src/Contoso.Web --configuration Release`.
- With both apps running: `pwsh -File ./scripts/Test-Website.ps1`.
- Preserve HTML encoding, CMS-driven product fields, draft/missing-item 404s,
  and HTTP 503 for unavailable CMS content. Do not turn API failures into a
  healthy empty catalog or duplicate CMS data in this repository.
- Optional Azure onboarding runs from the **CMS fork** with
  `infra/Initialize-Fork.ps1`: Plan -> Provision -> Initialize -> Finalize -> Verify.
  Never copy upstream Azure parameters, client IDs, passwords or variables.
- The operator first installs and hardens the new hosted CMS; only then use
  normal Actions. CMS Actions must succeed before the first website Actions run.
- Each fork pair owns one isolated B2 plan and one Insights component/workspace.
  This workflow deploys only this app through its main-only `dev` environment.
- Five non-secret environment variables are configured by the CMS helper:
  `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`,
  `AZURE_RESOURCE_GROUP`, `AZURE_WEBAPP_NAME`. Client ID/app name must belong
  to the website deployment identity/app, not the CMS or infrastructure identity.
- OIDC avoids GitHub secrets; CMS runtime secrets stay in Key Vault. Never paste
  passwords/tokens into instructions, chat, logs or tracked configuration.
- Keep SHA-pinned Node 24 actions, main-only deployment gates, least-privilege
  OIDC trust, HTTPS and disabled publishing passwords.
- Ask before billable Azure changes, policy/permission changes, new services,
  commits/pushes, workflow dispatch or destructive operations.
- Preserve existing local data and global authentication configuration. Never
  reset the CMS, weaken gates or broaden Azure access to make this app work.
- Stop on wrong targets, policy/SSO/MFA/permission failures or repeated errors.
  Explain evidence and obtain a bounded recovery decision.
- Report checks actually run and real workflow results. Instruction files guide
  assistants; environment policies, RBAC and bootstrap checks enforce boundaries.
