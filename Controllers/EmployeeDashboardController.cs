using Google.Cloud.Firestore;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace EmployeeVerificationSystem.Controllers
{
    [Authorize(Roles = "employee")]
    public class EmployeeDashboardController : Controller
    {
        private readonly FirestoreDb _firestore;

        public EmployeeDashboardController(FirestoreDb firestore)
        {
            _firestore = firestore;
        }

        public async Task<IActionResult> Index()
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";

            var documents = new[] {
    "id_document",
    "employment_contract",
    "certificates",
    "proof_of_residence",
    "academic_transcript"
};


            int completed = 0;
            Dictionary<string, string> statusMap = new();
            List<string> recentActivity = new();

            // Check uploaded_documents instead of verifications
            foreach (var docKey in documents)
            {
                var doc = await _firestore.Collection("uploaded_documents")
                    .Document(uid)
                    .Collection("documents")
                    .Document(docKey)
                    .GetSnapshotAsync();

                if (doc.Exists)
                {
                    var data = doc.ToDictionary();
                    var status = data.ContainsKey("status") ? data["status"]?.ToString() ?? "Uploaded" : "Uploaded";
                    statusMap[docKey] = status;

                    // Count only if status is meaningful
                    if (status != "Not Submitted" && status != "Pending")
                        completed++;

                    if (data.ContainsKey("uploadDate") && data["uploadDate"] is Timestamp ts)
                    {
                        var date = ts.ToDateTime().ToString("MMM dd, yyyy");
                        var label = docKey.Replace("_", " ").Replace("document", "Document").Replace("contract", "Contract");
                        recentActivity.Add($"{label} uploaded – {date}");
                    }
                }
                else
                {
                    statusMap[docKey] = "Not Submitted";
                }
            }

            // Check verification form submission
            var verificationQuery = await _firestore.Collection("verifications")
                .WhereEqualTo("uid", uid)
                .GetSnapshotAsync();

            if (verificationQuery.Documents.Count > 0)
            {
                completed++;
                statusMap["verification"] = "Submitted";

                var data = verificationQuery.Documents[0].ToDictionary();
                var submittedTimestamp = data.ContainsKey("submittedAt")
                    ? data["submittedAt"]
                    : data.ContainsKey("submitted_at") ? data["submitted_at"] : null;

                if (submittedTimestamp is Timestamp ts)
                {
                    var date = ts.ToDateTime().ToString("MMM dd, yyyy");
                    recentActivity.Add($"Verification form submitted – {date}");
                }
            }
            else
            {
                statusMap["verification"] = "Not Submitted";
            }

            // Calculate percentage
            double percentage = Math.Round((double)completed / (documents.Length + 1) * 100, 1);

            ViewBag.CompletionPercentage = percentage;
            ViewBag.StatusMap = statusMap;
            ViewBag.RecentActivity = recentActivity;

            return View();
        }
    }
}
