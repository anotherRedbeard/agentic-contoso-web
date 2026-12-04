#Requires -Version 7.0
[CmdletBinding()]
param(
    [string] $WebBaseUrl = 'http://localhost:5100',
    [string] $CmsBaseUrl = 'http://localhost:5000',
    [guid] $DraftId = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd'
)

$ErrorActionPreference = 'Stop'

function Assert-Website([bool] $Condition, [string] $Message) {
    if (-not $Condition) { throw $Message }
}

try {
    $catalog = Invoke-RestMethod "$($CmsBaseUrl.TrimEnd('/'))/umbraco/delivery/api/v2/content?filter=contentType:product&sort=name:asc&take=12"
    $page = Invoke-WebRequest $WebBaseUrl -SkipHttpErrorCheck
    Assert-Website ($page.StatusCode -eq 200) "Catalog page returned $($page.StatusCode), expected 200."
    $cardCount = [regex]::Matches($page.Content, 'data-product-id="[0-9a-f-]+"').Count
    Assert-Website ($cardCount -eq @($catalog.items).Count) 'Website cards do not match the first CMS page.'
    foreach ($product in $catalog.items) {
        Assert-Website ($page.Content.Contains([string] $product.id)) "Missing catalog item $($product.id)."
        $detail = Invoke-WebRequest "$($WebBaseUrl.TrimEnd('/'))/products/$($product.id)" -SkipHttpErrorCheck
        Assert-Website ($detail.StatusCode -eq 200) "Product $($product.id) returned $($detail.StatusCode)."
        $text = [Net.WebUtility]::HtmlDecode($detail.Content)
        Assert-Website ($text.Contains($product.properties.productName) -and $text.Contains($product.properties.sku)) "Product $($product.id) details differ from the CMS."
    }
    $cmsDraft = Invoke-WebRequest "$($CmsBaseUrl.TrimEnd('/'))/umbraco/delivery/api/v2/content/item/$DraftId" -SkipHttpErrorCheck
    Assert-Website ($cmsDraft.StatusCode -eq 404) 'Draft fixture is no longer unpublished in the CMS.'
    $draft = Invoke-WebRequest "$($WebBaseUrl.TrimEnd('/'))/products/$DraftId" -SkipHttpErrorCheck
    Assert-Website ($draft.StatusCode -eq 404 -and $draft.Content.Contains('Product not found')) 'Website must not display a draft product.'
    Assert-Website (-not $page.Content.Contains([string] $DraftId)) 'Draft leaked into the website catalog.'
    $missing = Invoke-WebRequest "$($WebBaseUrl.TrimEnd('/'))/products/99999999-9999-4999-8999-999999999999" -SkipHttpErrorCheck
    Assert-Website ($missing.StatusCode -eq 404 -and $missing.Content.Contains('Product not found')) 'Missing product must display a friendly 404.'
    Write-Host "PASS: $cardCount CMS products rendered with matching detail pages; draft and missing products return 404."
    exit 0
}
catch {
    Write-Error "Website smoke check failed: $($_.Exception.Message)" -ErrorAction Continue
    exit 1
}
