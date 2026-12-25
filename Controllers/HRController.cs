using EmployeeVerificationSystem.Models;
using Google.Cloud.Firestore;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace EmployeeVerificationSystem.Controllers
{
    [Authorize(Roles = "hr")]
    public class HRController : Controller
    {
        private readonly FirestoreDb _firestore;

        public HRController(FirestoreDb firestore)
        {
            _firestore = firestore;
        }
        //Document Verification
        [HttpGet]
        public async Task<IActionResult> DocumentVerification()
        {
            var allDocs = new List<UploadedDocumentViewModel>();

            // Get all user UIDs under uploaded_documents
            var userDocs = await _firestore.Collection("uploaded_documents").ListDocumentsAsync().ToListAsync();

            foreach (var userDoc in userDocs)
            {
                var uid = userDoc.Id;
                var docSnapshots = await userDoc.Collection("documents").GetSnapshotAsync();

                foreach (var doc in docSnapshots.Documents)
                {
                    var data = doc.ToDictionary();
                    allDocs.Add(new UploadedDocumentViewModel
                    {
                        Uid = uid,
                        DocumentKey = doc.Id,
                        DocumentType = data.GetValueOrDefault("documentType")?.ToString() ?? "Unknown",
                        FileName = data.GetValueOrDefault("fileName")?.ToString() ?? "N/A",
                        Status = data.GetValueOrDefault("status")?.ToString() ?? "Not Uploaded",
                        UploadedBy = data.GetValueOrDefault("uploadedBy")?.ToString() ?? "Unknown",
                        UploadDate = data.GetValueOrDefault("uploadDate") is Timestamp ts ? ts.ToDateTime().ToString("yyyy-MM-dd") : "N/A",
                        Feedback = data.GetValueOrDefault("feedback")?.ToString() ?? "No feedback yet."
                    });
                }
            }

            return View(allDocs);
        }
        //End Document Verification

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> ReviewDocument(string uid, string documentKey, string status, string feedback)
        {
            if (string.IsNullOrWhiteSpace(uid) || string.IsNullOrWhiteSpace(documentKey))
            {
                TempData["Error"] = "Missing document information.";
                return RedirectToAction("DocumentVerification");
            }

            if (status is not ("Verified" or "Rejected" or "Uploaded"))
            {
                TempData["Error"] = "Invalid document status.";
                return RedirectToAction("DocumentVerification");
            }

            await _firestore.Collection("uploaded_documents")
                .Document(uid)
                .Collection("documents")
                .Document(documentKey)
                .UpdateAsync(new Dictionary<string, object>
                {
                    { "status", status },
                    { "feedback", string.IsNullOrWhiteSpace(feedback) ? "Reviewed by HR" : feedback.Trim() },
                    { "reviewedAt", Timestamp.GetCurrentTimestamp() },
                    { "reviewedBy", User.FindFirst(ClaimTypes.Name)?.Value ?? "HR" }
                });

            TempData["Success"] = $"Document marked as {status}.";
            return RedirectToAction("DocumentVerification");
        }

        //Notifications
        [HttpGet]
        public async Task<IActionResult> Notifications()
        {
            var hrUid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var hrEmail = User.FindFirst(ClaimTypes.Name)?.Value ?? "";

            var snapshot = await _firestore.Collection("notifications")
                .WhereEqualTo("recipientRole", "HR")
                .OrderByDescending("timestamp")
                .GetSnapshotAsync();

            var notifications = snapshot.Documents.Select(doc =>
            {
                var data = doc.ToDictionary();
                return new
                {
                    Title = data.GetValueOrDefault("title")?.ToString() ?? "Untitled",
                    Message = data.GetValueOrDefault("message")?.ToString() ?? "",
                    Status = data.GetValueOrDefault("status")?.ToString() ?? "Info",
                    Action = data.GetValueOrDefault("action")?.ToString() ?? "None",
                    Timestamp = data.GetValueOrDefault("timestamp") is Timestamp ts ? ts.ToDateTime().ToString("yyyy-MM-dd HH:mm") : "Unknown",
                    Priority = data.GetValueOrDefault("priority")?.ToString() ?? "Normal",
                    Read = data.GetValueOrDefault("read") is bool b && b
                };
            }).ToList();

            ViewBag.Notifications = notifications;
            ViewBag.Name = User.FindFirst("Name")?.Value ?? "";
            ViewBag.Surname = User.FindFirst("Surname")?.Value ?? "";
            ViewBag.Role = User.FindFirst(ClaimTypes.Role)?.Value ?? "HR";

            return View();
        }//End Notifications

        //Send Notification To HR
        [HttpPost]
        public async Task<IActionResult> SendNotificationToHR(string title, string message, string status = "Info", string action = "None", string priority = "Normal")
        {
            var senderEmail = User.FindFirst(ClaimTypes.Name)?.Value ?? "unknown@example.com";

            var data = new Dictionary<string, object>
    {
        { "recipientRole", "HR" },
        { "title", title },
        { "message", message },
        { "status", status },
        { "action", action },
        { "priority", priority },
        { "timestamp", Timestamp.GetCurrentTimestamp() },
        { "from", senderEmail },
        { "read", false }
    };

            await _firestore.Collection("notifications").AddAsync(data);

            TempData["Success"] = "Notification sent to HR successfully.";
            return RedirectToAction("Notifications");
        }//End Send Notification To HR

        //Verify Employees
        public async Task<IActionResult> VerifyEmployees()
        {
            QuerySnapshot snapshot = await _firestore.Collection("verifications").GetSnapshotAsync();

            var verifications = snapshot.Documents.Select(doc =>
            {
                var data = doc.ToDictionary();
                return new EmployeeVerificationViewModel
                {
                    fullName = data.GetValueOrDefault("fullName")?.ToString() ?? "",
                    employeeUid = doc.Id,
                    department = data.GetValueOrDefault("department")?.ToString() ?? "",
                    position = data.GetValueOrDefault("position")?.ToString() ?? "",
                    status = data.GetValueOrDefault("status")?.ToString() ?? "Unverified",
                    submittedAt = data.GetValueOrDefault("submittedAt") is Timestamp ts ? ts.ToDateTime() : null
                };
            }).ToList();

            return View(verifications);
        }//End Verify Employees

        //View Request
        [HttpGet]
        public async Task<IActionResult> ViewRequest(string uid)
        {
            var docRef = _firestore.Collection("verifications").Document(uid);
            var snapshot = await docRef.GetSnapshotAsync();

            if (!snapshot.Exists)
            {
                TempData["Error"] = "Verification record not found.";
                return RedirectToAction("VerifyEmployees");
            }

            var data = snapshot.ToDictionary();

            var model = new EmployeeVerificationViewModel
            {
                employeeUid = uid,
                fullName = data.GetValueOrDefault("fullName")?.ToString() ?? "",
                department = data.GetValueOrDefault("department")?.ToString() ?? "",
                position = data.GetValueOrDefault("position")?.ToString() ?? "",
                status = data.GetValueOrDefault("status")?.ToString() ?? "Unverified",
                submittedAt = data.GetValueOrDefault("submittedAt") is Timestamp ts ? ts.ToDateTime() : null
            };

            return View(model);
        }//End View Request


        //Verification Logs
        [HttpGet]
        public async Task<IActionResult> VerificationLogs(string search, string roleFilter, string statusFilter)
        {
            QuerySnapshot snapshot = await _firestore.Collection("verifications").GetSnapshotAsync();

            var verifications = snapshot.Documents.Select(doc =>
            {
                var data = doc.ToDictionary();
                return new EmployeeVerificationViewModel
                {
                    fullName = data.GetValueOrDefault("fullName")?.ToString() ?? "",
                    employeeUid = doc.Id,
                    department = data.GetValueOrDefault("department")?.ToString() ?? "",
                    position = data.GetValueOrDefault("position")?.ToString() ?? "",
                    status = data.GetValueOrDefault("status")?.ToString() ?? "Unverified",
                    submittedAt = data.GetValueOrDefault("submittedAt") is Timestamp ts ? ts.ToDateTime() : null
                };
            }).ToList();

            // Apply filters
            if (!string.IsNullOrWhiteSpace(search))
                verifications = verifications.Where(v => v.fullName.Contains(search, StringComparison.OrdinalIgnoreCase)).ToList();

            if (!string.IsNullOrWhiteSpace(roleFilter) && roleFilter != "All")
                verifications = verifications.Where(v => v.position.Equals(roleFilter, StringComparison.OrdinalIgnoreCase)).ToList();

            if (!string.IsNullOrWhiteSpace(statusFilter) && statusFilter != "All")
                verifications = verifications.Where(v => v.status.Equals(statusFilter, StringComparison.OrdinalIgnoreCase)).ToList();

            ViewBag.Search = search;
            ViewBag.RoleFilter = roleFilter;
            ViewBag.StatusFilter = statusFilter;

            return View(verifications);
        }
        //End Verification Logs

        //System Performance
        public async Task<IActionResult> SystemPerformance()
        {
            var verifications = await _firestore.Collection("verifications").GetSnapshotAsync();
            var users = await _firestore.Collection("users").GetSnapshotAsync();

            int totalVerifications = verifications.Count;
            int totalUsers = users.Count;
            int adminCount = 0;
            double totalProcessingDays = 0;
            int pendingCount = 0;

            foreach (var doc in verifications.Documents)
            {
                var data = doc.ToDictionary();
                if (data.TryGetValue("status", out var statusObj) && statusObj?.ToString() == "Pending" &&
                    data.TryGetValue("submitted_at", out var submittedObj) && submittedObj is Timestamp ts)
                {
                    totalProcessingDays += (DateTime.UtcNow - ts.ToDateTime()).TotalDays;
                    pendingCount++;
                }
            }

            foreach (var user in users.Documents)
            {
                var data = user.ToDictionary();
                if (data.TryGetValue("role", out var roleObj) && roleObj?.ToString()?.ToLower() == "admin")
                    adminCount++;
            }

            double verificationRate = totalUsers > 0 ? (totalVerifications * 100.0) / totalUsers : 0;
            double avgProcessingTime = pendingCount > 0 ? totalProcessingDays / pendingCount : 0;

            ViewBag.VerificationRate = Math.Round(verificationRate, 1);
            ViewBag.AvgProcessingTime = Math.Round(avgProcessingTime, 1);
            ViewBag.ActiveAdmins = adminCount;
            ViewBag.SystemUptime = "99.8%";

            return View();
        }//End System Performance

        //Approve Request
        [HttpPost]
        public async Task<IActionResult> ApproveRequest(string uid)
        {
            var hrUid = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value ?? "";
            var hrEmail = User.FindFirst(System.Security.Claims.ClaimTypes.Name)?.Value ?? "unknown@example.com";

            var docRef = _firestore.Collection("verifications").Document(uid);
            var snapshot = await docRef.GetSnapshotAsync();

            if (!snapshot.Exists)
            {
                TempData["Error"] = "Verification record not found.";
                return RedirectToAction("VerifyEmployees");
            }

            var data = snapshot.ToDictionary();

            await docRef.UpdateAsync(new Dictionary<string, object> {
                { "status", "Approved" }
            });

            await _firestore.Collection("audit_logs").AddAsync(new Dictionary<string, object> {
                { "hrUid", hrUid },
                { "hrEmail", hrEmail },
                { "employeeUid", uid },
                { "employeeEmail", data.GetValueOrDefault("email") ?? "" },
                { "fullName", data.GetValueOrDefault("fullName") ?? "" },
                { "idNumber", data.GetValueOrDefault("idNumber") ?? "" },
                { "action", "Approved" },
                { "reason", "" },
                { "timestamp", Timestamp.GetCurrentTimestamp() }
            });

            TempData["Success"] = "Verification approved.";
            return RedirectToAction("VerifyEmployees");
        }//End Approve Request

        //Reject Request
        [HttpPost]
        public async Task<IActionResult> RejectRequest(string uid)
        {
            var hrUid = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value ?? "";
            var hrEmail = User.FindFirst(System.Security.Claims.ClaimTypes.Name)?.Value ?? "unknown@example.com";

            var docRef = _firestore.Collection("verifications").Document(uid);
            var snapshot = await docRef.GetSnapshotAsync();

            if (!snapshot.Exists)
            {
                TempData["Error"] = "Verification record not found.";
                return RedirectToAction("VerifyEmployees");
            }

            var data = snapshot.ToDictionary();

            await docRef.UpdateAsync(new Dictionary<string, object> {
                { "status", "Rejected" }
            });

            await _firestore.Collection("audit_logs").AddAsync(new Dictionary<string, object> {
                { "hrUid", hrUid },
                { "hrEmail", hrEmail },
                { "employeeUid", uid },
                { "employeeEmail", data.GetValueOrDefault("email") ?? "" },
                { "fullName", data.GetValueOrDefault("fullName") ?? "" },
                { "idNumber", data.GetValueOrDefault("idNumber") ?? "" },
                { "action", "Rejected" },
                { "reason", "" },
                { "timestamp", Timestamp.GetCurrentTimestamp() }
            });

            TempData["Success"] = "Verification rejected.";
            return RedirectToAction("VerifyEmployees");
        }//End Reject Request

        //Support Request
        [HttpGet]
        public IActionResult Support() => View(new SupportRequestViewModel());

        [HttpPost]
        [ValidateAntiForgeryToken]
        public Task<IActionResult> SubmitHRSupportRequest(SupportRequestViewModel model)
            => Support(model);

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Support(SupportRequestViewModel model)
        {
            if (!ModelState.IsValid)
                return View("Support", model);

            try
            {
                var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
                var name = User.FindFirst("Name")?.Value ?? "Unknown";
                var email = User.FindFirst(ClaimTypes.Name)?.Value ?? "unknown@example.com";

                var data = new Dictionary<string, object>
        {
            { "uid", uid },
            { "name", name },
            { "email", email },
            { "role", "HR" },
            { "message", model.Message },
            { "timestamp", Timestamp.GetCurrentTimestamp() },
            { "status", "Open" }
        };

                await _firestore.Collection("hr_support_requests").AddAsync(data);

                // Optional: Notify admin
                var notification = new Dictionary<string, object>
        {
            { "recipientRole", "Administrator" },
            { "recipientEmail", "admin@system.local" },
            { "message", $"New HR support request from {name}: {model.Message}" },
            { "status", "Delivered" },
            { "timestamp", Timestamp.GetCurrentTimestamp() },
            { "from", email }
        };

                await _firestore.Collection("notifications").AddAsync(notification);

                TempData["Success"] = "Your support request has been submitted successfully.";
                return RedirectToAction("Support");
            }
            catch (Exception ex)
            {
                TempData["Error"] = $"Error submitting request: {ex.Message}";
                return View("Support", model);
            }
        }
        //Support Request

    }
}
