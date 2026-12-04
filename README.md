# Agentic Contoso Web

The public-facing website for Contoso, a fictional company with an outdoor-gear catalog and
support portal used to practice AI-assisted engineering.

This is a teaching environment, not a production reference architecture or a
demonstration of unattended software delivery.

## Status

A deliberately small ASP.NET Core Razor Pages website targeting .NET 10. It
calls Umbraco's published Content Delivery API on the server and renders a
product catalog and product details. No React, npm, database, Docker, editorial
login, or API key is needed for the website.

## Companion repositories

| Repository | Responsibility |
| --- | --- |
| `agentic-contoso-web` (this repository) | Public-facing outdoor-gear catalog and support experience |
| [agentic-contoso-cms](../agentic-contoso-cms/README.md) | Umbraco editorial application, content models, publication rules, and content API |
| `agentic-contoso-infra` (planned) | Shared Azure Bicep infrastructure for independently deployed environments |
| [agentic-engineering-workshop](../agentic-engineering-workshop/README.md) | Delivery agenda, exercises, measurement approach, and customer-adaptation guidance |

These are intended as sibling local repositories. The names and sample domain
are independent of any particular customer or delivery.

## Intended architecture

Content authors manage products, categories, and support articles in the CMS.
This website consumes the CMS's published-content API to present that content
to visitors. It does not duplicate editorial storage or provide a second CMS.

Sample products include fictional tents, backpacks, and sleeping bags, with
associated setup guides and care instructions. Attributes such as capacity,
weight, and season provide familiar examples for filtering exercises.

Two application repositories provide enough separation to practice API contracts
and cross-repository changes. A third backend service and a separate search
index are not required for the baseline.

## Initial scope

- Public product listing, paged at 12 products per page.
- Product detail pages with name, description, category, SKU, and USD price.
- Published content only, including direct detail URLs.
- Product counts from the CMS and previous/next navigation when needed.
- Clear empty, missing-content, and API-failure states.
- Focused tests and independent acceptance scenarios.
- Verified local setup and instructions for connecting to the CMS.

Filtering, search, images, support documents, CI, and workshop templates are
follow-up exercises, not prerequisites for this basic catalog.

CMS administration, commerce, payments, customer accounts, enterprise
integrations, Kubernetes, automatic per-PR hosting, and autonomous merging are
out of scope initially.

## Connection to the CMS

The website's `CatalogClient` uses `HttpClient` to call:

- `GET /umbraco/delivery/api/v2/content?filter=contentType:product&sort=name:asc&skip=0&take=12`
- `GET /umbraco/delivery/api/v2/content/item/{id}`

Product fields come from `properties.productName`, `sku`, `description`, `price`,
and `category`. The sample price is displayed as USD; there is no checkout.
Details use Umbraco GUIDs, not names or slugs. A CMS 404 becomes a friendly website
404. Unreachable CMS responses, timeouts, and invalid responses show an unavailable
message with HTTP 503 rather than silently pretending the catalog is empty.

Calls are server-to-server, so no additional browser CORS configuration is needed.
There is no website content cache: refresh after publishing CMS edits. Pages use
normal Razor HTML encoding; product descriptions are plain text, not raw HTML.

The CMS owns publication enforcement at its API boundary. The website must not
use editorial credentials or draft-preview access for public content requests.
Verify that unpublished content cannot appear through page rendering, any
public website endpoints, or caching if introduced.

## Engineering workflow

- Define bounded issues with scope, exclusions, acceptance criteria, and
  expected validation.
- Identify CMS dependencies before implementation; coordinate API-contract
  changes through linked issues and PRs.
- Keep changes focused and run relevant checks.
- Validate the integrated CMS-to-public-web behavior, not only mocked responses.
- Keep acceptance checks independent of the implementing agent where practical.
- Report executed checks, failures, limitations, and unresolved risks explicitly.
- Require authorized human review and required checks before merge; agents
  must not weaken gates to obtain a passing result.
- Limit correction attempts and escalate unresolved failures.

## Local workflow

Install the [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0) or
a compatible newer SDK. First run the sibling CMS following its README, complete
its one-time installation, and verify that products are published.

In a CMS terminal, from `agentic-contoso-cms`:

```powershell
dotnet run --project .\src\Contoso.Cms
```

In a separate terminal, from this `agentic-contoso-web` repository:

```powershell
dotnet run --project .\src\Contoso.Web
```

Open **http://localhost:5100**. The CMS stays on **http://localhost:5000**; its
editorial sign-in is separate and is not required by website visitors. Stop
either application in its terminal with Ctrl+C. Leave the CMS running while
browsing the website.

The CMS address is `Cms:BaseUrl` in `src\Contoso.Web\appsettings.json`. To use a
different local or hosted CMS without editing files:

```powershell
$env:Cms__BaseUrl = 'http://localhost:5000'
dotnet run --project .\src\Contoso.Web
```

The configured address must be reachable from the website's server. Another
developer's `localhost` is not this machine; they can run their own local CMS or
use a shared hosted instance. Use HTTPS for remote hosting; local development is
HTTP. Never disable certificate validation to connect to a hosted CMS.

Build and run the live integration smoke check (PowerShell 7):

```powershell
dotnet build .\src\Contoso.Web
pwsh -File .\scripts\Test-Website.ps1
```

The smoke check compares the actual website to the running CMS and checks
published detail pages, the seeded unpublished draft, and a missing product.
It does not create, edit, publish, or delete CMS content.

```text
src\Contoso.Web\Pages\       Catalog and detail Razor pages
src\Contoso.Web\Services\    Small typed CMS client and response records
src\Contoso.Web\wwwroot\     Local CSS only; no external frontend dependencies
scripts\Test-Website.ps1     Live CMS-to-website smoke checks
```

Azure infrastructure will use Bicep in the planned `agentic-contoso-infra`
repository, shared across separate facilitator-subscription deployments. Azure
hosting is optional; the local workflow remains the baseline. Hosting services
remain undecided.

## Public sharing and licensing

Intended for eventual public sharing through personal GitHub accounts. No remote
or publication has been configured.

- Use fictional data and original or appropriately licensed assets.
- Do not include customer code, confidential architecture, identifiers,
  engagement records, internal-only materials, credentials, or personal data.
- Keep secrets outside source control and provide placeholder examples only.
- Confirm applicable sharing requirements, select a repository license, and
  include required dependency/asset notices before publication.

No license has been selected yet.

## Next implementation milestone

Keep the initial catalog and details working end to end. Add filters, images,
or support links only as a separate, bounded feature agreed with the CMS owner.
