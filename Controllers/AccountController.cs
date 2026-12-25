using EmployeeVerificationSystem.Models;
using EmployeeVerificationSystem.Services;
using Google.Apis.Auth.OAuth2;
using Google.Cloud.Firestore;
using Grpc.Auth;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace EmployeeVerificationSystem.Controllers
{
    public class AccountController : Controller
    {
        private readonly FirebaseAuthService _firebase;
        private readonly IConfiguration _config;
        private readonly IHttpClientFactory _httpClientFactory;

        public AccountController(FirebaseAuthService firebase, IConfiguration config, IHttpClientFactory httpClientFactory)
        {
            _firebase = firebase;
            _config = config;
            _httpClientFactory = httpClientFactory;
        }

        //Select Role
        [HttpGet]
        public IActionResult SelectRole() => View();//End Select Role

        //Register
        [HttpGet]
        public IActionResult Register(string role)
        {
            if (string.IsNullOrEmpty(role))
                return RedirectToAction("SelectRole");

            var normalizedRole = role.Trim().ToLowerInvariant();
            if (normalizedRole is not ("employee" or "hr"))
            {
                TempData["Error"] = "Administrator accounts must be provisioned by an existing administrator.";
                return RedirectToAction("SelectRole");
            }

            ViewBag.Role = normalizedRole;
            return View();
        }
        [HttpPost]
        public async Task<IActionResult> Register(string email, string password, string role, IFormCollection form)
        {
            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password))
            {
                ViewBag.Error = "Email and password are required.";
                ViewBag.Role = role.ToLower();
                return View();
            }

            try
            {
                var normalizedEmail = email.Trim().ToLowerInvariant();
                var normalizedRole = role.Trim().ToLowerInvariant();

                if (normalizedRole is not ("employee" or "hr"))
                {
                    ViewBag.Error = "Administrator accounts must be provisioned by an existing administrator.";
                    ViewBag.Role = normalizedRole;
                    return View();
                }

                if (form["ConfirmPassword"].ToString() != password)
                {
                    ViewBag.Error = "Passwords do not match.";
                    ViewBag.Role = normalizedRole;
                    return View();
                }

                var otherData = new Dictionary<string, object>
                {
                    { "email", normalizedEmail },
                    { "role", normalizedRole },
                    { "name", form["Name"].ToString().Trim() },
                    { "surname", form["Surname"].ToString().Trim() },
                    { "southAfricanId", form["SouthAfricanId"].ToString().Trim() },
                    { "phone", form["PhoneNumber"].ToString().Trim() },
                    { "createdAt", Timestamp.GetCurrentTimestamp() }
                };

                if (normalizedRole == "employee")
                {
                    otherData["department"] = form["Department"].ToString().Trim();
                    otherData["position"] = form["Position"].ToString().Trim();
                }

                var user = await _firebase.CreateUserAsync(normalizedEmail, password, normalizedRole, otherData);

                var credentialPath = _config["Firebase:ServiceAccountPath"];
                var projectId = _config["Firebase:ProjectId"];

                var db = new FirestoreDbBuilder
                {
                    ProjectId = projectId,
                    ChannelCredentials = GoogleCredential.FromFile(credentialPath).ToChannelCredentials()
                }.Build();

                otherData["uid"] = user.Uid.ToLower(); // normalize UID
                await db.Collection("users").Document(user.Uid).SetAsync(otherData, SetOptions.MergeAll);

                ViewBag.Message = "User created successfully!";
                return RedirectToAction("Login");
            }
            catch (Exception ex)
            {
                ViewBag.Error = "Error: " + ex.Message;
                ViewBag.Role = role.ToLower();
                return View();
            }
        }//End Register

        //Login
        [HttpGet]
        public IActionResult Login() => View();
        [HttpPost]
        public async Task<IActionResult> Login(LoginViewModel model)
        {
            if (!ModelState.IsValid) return View(model);

            var normalizedEmail = model.Email.Trim().ToLower();
            var normalizedRole = model.Role.Trim().ToLower();

            // Sign in via Firebase Authentication
            var tokenObj = await _firebase.SignInWithEmailPasswordAsync(normalizedEmail, model.Password);
            if (tokenObj == null)
            {
                ViewBag.Error = "Invalid credentials";
                return View(model);
            }

            var idToken = tokenObj.RootElement.GetProperty("idToken").GetString();
            var decoded = await _firebase.VerifyIdTokenAsync(idToken);
            var uid = decoded.Uid;

            // 🔍 Check if user exists in Firestore
            var credentialPath = _config["Firebase:ServiceAccountPath"];
            var projectId = _config["Firebase:ProjectId"];

            var db = new FirestoreDbBuilder
            {
                ProjectId = projectId,
                ChannelCredentials = GoogleCredential.FromFile(credentialPath).ToChannelCredentials()
            }.Build();

            var userDoc = await db.Collection("users").Document(uid).GetSnapshotAsync();
            if (!userDoc.Exists)
            {
                ViewBag.Error = "Email not found.";
                return View(model);
            }

            // Get role from claims or fallback to Firestore
            object? actualRole;
            if (!decoded.Claims.TryGetValue("role", out actualRole))
            {
                if (userDoc.TryGetValue("role", out string firestoreRole))
                {
                    actualRole = firestoreRole.ToLower();
                }
                else
                {
                    ViewBag.Error = "Role claim not found and no role in Firestore.";
                    return View(model);
                }
            }

            var actualNormalized = actualRole?.ToString()?.Trim().ToLower();
            if (normalizedRole != actualNormalized)
            {
                ViewBag.Error = $"Role mismatch. You selected '{model.Role}' but this account is registered as '{actualRole}'.";
                return View(model);
            }

            // Fetch user details
            string name = "", surname = "", employeeNumber = "", email = normalizedEmail;
            if (userDoc.TryGetValue("name", out string nm)) name = nm;
            if (userDoc.TryGetValue("surname", out string sn)) surname = sn;
            if (userDoc.TryGetValue("employeeNumber", out string empNo)) employeeNumber = empNo;
            if (userDoc.TryGetValue("email", out string em)) email = em;

            // Create claims
            var claims = new List<Claim>
    {
        new Claim(ClaimTypes.NameIdentifier, uid.ToLower()),
        new Claim(ClaimTypes.Name, email),
        new Claim("Name", name),
        new Claim("Surname", surname),
        new Claim("EmployeeNumber", employeeNumber),
        new Claim("idToken", idToken),
        new Claim(ClaimTypes.Role, actualNormalized ?? "")
    };

            var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
            var principal = new ClaimsPrincipal(identity);
            await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, principal);

            // Redirect based on role
            return actualNormalized switch
            {
                "admin" => RedirectToAction("Index", "AdminDashboard"),
                "employee" => RedirectToAction("Index", "EmployeeDashboard"),
                "hr" => RedirectToAction("Index", "HRDashboard"),
                _ => RedirectToAction("AccessDenied", "Account", new { ReturnUrl = "/" })
            };
        }//End Login


        //Logout
        [HttpPost]
        public async Task<IActionResult> Logout()
        {
            await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
            return RedirectToAction("Index", "Home");
        }//End logout

        //Access Denied
        [HttpGet]
        public IActionResult AccessDenied(string? returnUrl)
        {
            ViewBag.ReturnUrl = returnUrl;
            return View();
        }//End Access Denied
    }
}
