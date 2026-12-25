using EmployeeVerificationSystem.Services;
using FirebaseAdmin;
using Google.Apis.Auth.OAuth2;
using Google.Cloud.Firestore;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;

var builder = WebApplication.CreateBuilder(args);

// ? Load Firebase settings
var firebase = builder.Configuration.GetSection("Firebase");
var configuredServiceAccountPath = firebase["ServiceAccountPath"];
var serviceAccountPath = !string.IsNullOrWhiteSpace(configuredServiceAccountPath) && !Path.IsPathRooted(configuredServiceAccountPath)
    ? Path.Combine(builder.Environment.ContentRootPath, configuredServiceAccountPath)
    : configuredServiceAccountPath;

// ? Initialize Firebase Admin SDK
if (!string.IsNullOrEmpty(serviceAccountPath) && File.Exists(serviceAccountPath))
{
    FirebaseApp.Create(new AppOptions
    {
        Credential = GoogleCredential.FromFile(serviceAccountPath)
    });
}
else
{
    Console.WriteLine("?? Firebase service account key not found. Check your configuration path.");
}

// ? Add MVC and other services
builder.Services.AddControllersWithViews();
builder.Services.AddHttpClient();
builder.Services.AddSingleton<FirebaseAuthService>();

// ? Add Firestore for dependency injection
builder.Services.AddSingleton(provider =>
{
    if (string.IsNullOrEmpty(serviceAccountPath) || !File.Exists(serviceAccountPath))
        throw new FileNotFoundException("Firebase service account file not found at " + serviceAccountPath);

    // ? Set environment variable so FirestoreDb picks it up
    Environment.SetEnvironmentVariable("GOOGLE_APPLICATION_CREDENTIALS", serviceAccountPath);

    string projectId = "employeeverificationsyst-7e56a";

    return FirestoreDb.Create(projectId); // ? No credential passed directly
});


// ? Configure authentication
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(options =>
    {
        options.LoginPath = "/Account/Login";
        options.AccessDeniedPath = "/Account/AccessDenied";
        options.Cookie.HttpOnly = true;
        options.Cookie.IsEssential = true;
        options.Cookie.SameSite = SameSiteMode.Lax;
        options.ExpireTimeSpan = TimeSpan.FromHours(8);
        options.SlidingExpiration = true;
    });

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// ? Build the app
var app = builder.Build();

// ? Middleware pipeline
if (app.Environment.IsDevelopment())
{
    app.UseDeveloperExceptionPage();
    app.UseSwagger();
    app.UseSwaggerUI();
}
else
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();

app.UseAuthentication();
app.UseAuthorization();

// ? Default route
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
