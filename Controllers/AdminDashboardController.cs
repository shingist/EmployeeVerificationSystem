using Google.Apis.Auth.OAuth2;
using Google.Cloud.Firestore;
using Grpc.Auth;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EmployeeVerificationSystem.Controllers
{
    [Authorize(Roles = "admin")]
    public class AdminDashboardController : Controller
    {
        private readonly IConfiguration _config;
        private readonly FirestoreDb _firestore;

        public AdminDashboardController(IConfiguration config)
        {
            _config = config;
            var projectId = _config["Firebase:ProjectId"];
            var credentialPath = _config["Firebase:ServiceAccountPath"];

            _firestore = new FirestoreDbBuilder
            {
                ProjectId = projectId,
                ChannelCredentials = GoogleCredential.FromFile(credentialPath).ToChannelCredentials()
            }.Build();
        }

        public async Task<IActionResult> Index()
        {
            var name = User.FindFirst("Name")?.Value ?? "";
            var surname = User.FindFirst("Surname")?.Value ?? "";
            var email = User.Identity?.Name ?? "";

            var verifications = await _firestore.Collection("verifications").GetSnapshotAsync();
            var users = await _firestore.Collection("users").GetSnapshotAsync();

            int totalVerifications = verifications.Count;
            int approvedCount = 0;
            int rejectedCount = 0;
            double totalProcessingDays = 0;
            int processedCount = 0;

            foreach (var doc in verifications.Documents)
            {
                if (doc.TryGetValue("status", out string status))
                {
                    status = status.ToLower();
                    if (status == "approved") approvedCount++;
                    else if (status == "rejected") rejectedCount++;
                }

                // Optional: Calculate average processing time
                if (doc.TryGetValue("submittedAt", out Timestamp submittedAt) &&
                    doc.TryGetValue("processedAt", out Timestamp processedAt))
                {
                    var duration = processedAt.ToDateTime() - submittedAt.ToDateTime();
                    totalProcessingDays += duration.TotalDays;
                    processedCount++;
                }
            }

            // Verification rate = (approved + rejected) / total * 100
            double verificationRate = totalVerifications > 0
                ? ((double)(approvedCount + rejectedCount) / totalVerifications) * 100
                : 0;

            // Average processing time
            double avgProcessingTime = processedCount > 0
                ? totalProcessingDays / processedCount
                : 0;

            // Get active administrators
            var admins = users.Documents
                .Where(doc => doc.TryGetValue("role", out string role) && role.ToLower() == "admin")
                .Select(doc =>
                {
                    string adminName = doc.TryGetValue("name", out string n) ? n : "Unknown";
                    string adminEmail = doc.TryGetValue("email", out string e) ? e : "N/A";
                    return $"{adminName} ({adminEmail})";
                })
                .ToList();

            ViewBag.Name = name;
            ViewBag.Surname = surname;
            ViewBag.Email = email;
            ViewBag.TotalVerifications = totalVerifications;
            ViewBag.ApprovedVerifications = approvedCount;
            ViewBag.RejectedVerifications = rejectedCount;
            ViewBag.TotalUsers = users.Count;
            ViewBag.VerificationRate = Math.Round(verificationRate, 1);
            ViewBag.AvgProcessingTime = Math.Round(avgProcessingTime, 1);
            ViewBag.ActiveAdmins = admins;

            return View();
        }
    }
}
