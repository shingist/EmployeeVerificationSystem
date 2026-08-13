using Google.Cloud.Firestore;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EmployeeVerificationSystem.Controllers
{
    [Authorize(Roles = "hr")]
    public class HRDashboardController : Controller
    {
        private readonly FirestoreDb _firestore;

        public HRDashboardController(FirestoreDb firestore)
        {
            _firestore = firestore;
        }

        public async Task<IActionResult> Index()
        {
            var verifications = await _firestore.Collection("verifications").GetSnapshotAsync();
            var users = await _firestore.Collection("users").GetSnapshotAsync();

            int totalVerifications = verifications.Count;
            int newCount = 0;
            int inProgressCount = 0;
            int totalUsers = users.Count;
            int adminCount = 0;

            double totalProcessingDays = 0;
            int pendingCount = 0;

            foreach (var doc in verifications.Documents)
            {
                var data = doc.ToDictionary();
                var status = data.ContainsKey("status") ? data["status"]?.ToString() ?? "" : "";
                var seen = data.ContainsKey("seenByHR") && data["seenByHR"] is bool b && b;

                if (status == "Pending" && !seen)
                    newCount++;
                else if (status == "Pending" && seen)
                    inProgressCount++;

                if (status == "Pending" && data.ContainsKey("submitted_at") && data["submitted_at"] is Timestamp ts)
                {
                    var submittedAt = ts.ToDateTime();
                    totalProcessingDays += (DateTime.UtcNow - submittedAt).TotalDays;
                    pendingCount++;
                }
            }

            foreach (var user in users.Documents)
            {
                var data = user.ToDictionary();
                if (data.ContainsKey("role") && data["role"]?.ToString()?.ToLower() == "admin")
                    adminCount++;
            }

            double verificationRate = totalUsers > 0 ? (totalVerifications * 100.0) / totalUsers : 0;
            double avgProcessingTime = pendingCount > 0 ? totalProcessingDays / pendingCount : 0;

            ViewBag.NewCount = newCount;
            ViewBag.InProgressCount = inProgressCount;
            ViewBag.TotalCount = totalVerifications;

            ViewBag.VerificationRate = Math.Round(verificationRate, 1);
            ViewBag.AvgProcessingTime = Math.Round(avgProcessingTime, 1);
            ViewBag.ActiveAdmins = adminCount;
            ViewBag.SystemUptime = "99.8%"; // Static for now

            return View();
        }
    }
}
