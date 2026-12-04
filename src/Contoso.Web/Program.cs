using Contoso.Web.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddRazorPages();
var cmsAddress = builder.Configuration["Cms:BaseUrl"];
if (!Uri.TryCreate(cmsAddress, UriKind.Absolute, out var cmsUri)
    || (cmsUri.Scheme != Uri.UriSchemeHttp && cmsUri.Scheme != Uri.UriSchemeHttps)
    || !string.IsNullOrEmpty(cmsUri.UserInfo)
    || !string.IsNullOrEmpty(cmsUri.Query)
    || !string.IsNullOrEmpty(cmsUri.Fragment))
{
    throw new InvalidOperationException("Cms:BaseUrl must be an HTTP(S) URL without credentials, a query, or a fragment.");
}

builder.Services.AddHttpClient<CatalogClient>(client =>
{
    client.BaseAddress = new Uri(cmsUri.AbsoluteUri.TrimEnd('/') + "/");
    client.Timeout = TimeSpan.FromSeconds(5);
});

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
}

app.UseRouting();

app.MapStaticAssets();
app.MapRazorPages()
   .WithStaticAssets();

app.Run();
