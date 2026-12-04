using System.Text.Json;
using Contoso.Web.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace Contoso.Web.Pages;

[ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
public class IndexModel(CatalogClient catalog, ILogger<IndexModel> logger) : PageModel
{
    public ProductPage Products { get; private set; } = new(0, []);
    public int PageNumber { get; private set; }
    public int PageCount => (int)Math.Ceiling((double)Products.Total / CatalogClient.PageSize);
    public bool CmsUnavailable { get; private set; }

    public async Task<IActionResult> OnGetAsync(int pageNumber = 1, CancellationToken cancellationToken = default)
    {
        if (pageNumber < 1 || pageNumber > int.MaxValue / CatalogClient.PageSize)
        {
            return NotFound();
        }

        PageNumber = pageNumber;
        try
        {
            Products = await catalog.GetProductsAsync(pageNumber, cancellationToken);
            if (pageNumber > Math.Max(1, PageCount))
            {
                return NotFound();
            }
        }
        catch (Exception exception) when (exception is HttpRequestException or JsonException
            || exception is OperationCanceledException && !cancellationToken.IsCancellationRequested)
        {
            logger.LogWarning(exception, "Could not load the product catalog from the CMS.");
            CmsUnavailable = true;
            Response.StatusCode = StatusCodes.Status503ServiceUnavailable;
        }

        return Page();
    }
}
