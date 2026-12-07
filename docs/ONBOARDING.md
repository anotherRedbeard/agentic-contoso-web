# Website fork onboarding

Start the assistant in this checkout so it discovers `AGENTS.md`,
`CLAUDE.md` or `.github/copilot-instructions.md`. These route setup work here.
Local development needs no cloud credentials or upstream passwords.

## Local first

1. Fork/clone both `anotherRedbeard/agentic-contoso-web` and
   `anotherRedbeard/agentic-contoso-cms` into your own account/organization.
   Verify each `origin` points to your fork; don't silently change remotes.
2. Install .NET 10 SDK, plus PowerShell 7 for smoke checks. No npm, Docker,
   SQL Server or Azure account is required.
3. In the CMS checkout run `dotnet run --project ./src/Contoso.Cms`.
   It copies its sanitized SQLite snapshot automatically. Supply your fork/team's
   local name/email/password privately at the first terminal prompt.
   Do not reinstall Umbraco, reset local state or request upstream credentials.
4. Here run `dotnet run --project ./src/Contoso.Web`.
   Open `http://localhost:5100`; the CMS stays at `http://localhost:5000`.
   Set `Cms__BaseUrl` in the process environment only if the CMS URL differs.
5. Run `dotnet build ./src/Contoso.Web --configuration Release`, then
   `pwsh -File ./scripts/Test-Website.ps1` with both apps running.
   This checks actual listing/detail rendering and draft/missing-item 404s.

Use the actual clone paths; sibling default names are convenient, not required.
The website's public requests need no editorial login or API key.
Local CMS login and a later hosted CMS login are deliberately separate.
Stop here unless Azure deployment is explicitly requested.

## Optional isolated Azure environment

Shared infrastructure lives **only in the CMS fork**. Locate that checkout and
read its `docs/ONBOARDING.md` before running any cloud setup. If missing, ask for
the CMS fork/path; do not create a separate infrastructure repository or deploy
upstream examples as a workaround.

The canonical source runbook is also available at:
https://github.com/anotherRedbeard/agentic-contoso-cms/blob/main/docs/ONBOARDING.md
Prefer the corresponding file in your CMS fork's checked-out revision.

The CMS runbook covers:

- Confirming both fork identities, subscription/tenant, regions, spending and
  one exact temporary SQL setup IP before any billable mutation.
- `infra/Initialize-Fork.ps1` stages: Plan (read-only cloud preview), Provision,
  Initialize (first CMS deployment before website), Finalize and Verify.
- Unique fork resource names, GitHub-reported immutable OIDC subjects,
  preservation of existing data/tags/protections, and safe resumption.
- Why initial installation must finish before routine infrastructure turns
  unattended installation off; no SQL bootstrap runs in routine CI.
- Main-only `dev` in both forks and separate `dev-infra` only in the CMS fork.
- Passwordless OIDC/SQL, runtime secrets in Key Vault, and no GitHub secrets.

For **this fork's** `dev` environment, the CMS helper configures:

| Variable | Meaning |
| --- | --- |
| `AZURE_CLIENT_ID` | Website-only deployment identity, not CMS/infrastructure |
| `AZURE_TENANT_ID` | Your selected tenant |
| `AZURE_SUBSCRIPTION_ID` | Your selected subscription |
| `AZURE_RESOURCE_GROUP` | Your fork pair's isolated group |
| `AZURE_WEBAPP_NAME` | Your website app |

The helper preserves reviewers and rejects conflicting branch policies.
Do not fill these from upstream values or place secrets in variables.
App Service supplies `Cms__BaseUrl` pointing to your hosted CMS.
Both apps share one B2 plan and one Insights component/workspace **inside your
own environment**; different developers do not share the upstream stack.

After Finalize, and only with permission, run/watch CMS Actions first. Then run
this fork's `Build and deploy website` workflow manually on `main`, or push an
approved main commit. PRs and other branches never deploy. The workflows use
Node 24 action runtimes; the applications remain on .NET 10.

Completion means an actual successful run and verified live content/details,
not merely generated variables or a green build. Verify the hosted CMS login
with its independently generated Key Vault password, not your local account.
Stop for approval on SSO/MFA, permissions, policy, region or target mismatches;
never widen trust, reset content or delete resources as an automatic recovery.
