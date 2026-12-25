using EmployeeVerificationSystem.Models;
using EmployeeVerificationSystem.Services;
using Google.Apis.Auth.OAuth2;
using Google.Cloud.Firestore;
using Grpc.Auth;
using FirebaseAdmin.Auth;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace EmployeeVerificationSystem.Controllers
{
    [Authorize(Roles = "admin")]
    public class AdminController : Controller
    {
        private readonly IConfiguration _config;
        private readonly FirestoreDb _firestore;
        private readonly FirebaseAuthService _firebaseAuth;

        //Dictionary list for departments
        private readonly Dictionary<string, double> departmentSalaries = new()
        {
            { "Budget Office", 42000 },
            { "Public Finance", 40000 },
            { "Economic Policy", 39000 },
            { "Asset and Liability Management", 41000 },
            { "Financial Accounting", 37000 },
            { "Supply Chain Management", 36000 },
            { "Intergovernmental Relations", 38000 },
            { "Tax Policy", 40000 },
            { "International Economic Policy", 39000 },
            { "Corporate Services", 35000 },
            { "Internal Audit", 37000 },
            { "Information Technology", 36000 },
            { "Human Resources", 34000 },
            { "Legal Services", 38000 }
        };

        public AdminController(IConfiguration config, FirebaseAuthService firebaseAuth)
        {
            _config = config;
            _firebaseAuth = firebaseAuth;
            var projectId = _config["Firebase:ProjectId"];
            var credentialPath = _config["Firebase:ServiceAccountPath"];

            _firestore = new FirestoreDbBuilder
            {
                ProjectId = projectId,
                ChannelCredentials = GoogleCredential.FromFile(credentialPath).ToChannelCredentials()
            }.Build();
        }

        //User Management
        public async Task<IActionResult> UserManagement()
        {
            // Fetch verifications first
            var verificationSnapshot = await _firestore.Collection("verifications").GetSnapshotAsync();

            // Build a UID → verification map
            var verificationMap = verificationSnapshot.Documents.ToDictionary(
                doc => doc.GetValue<string>("uid"),
                doc => doc.ToDictionary()
            );

            // Fetch users
            var userSnapshot = await _firestore.Collection("users").GetSnapshotAsync();

            var users = userSnapshot.Documents.Select(doc =>
            {
                var data = doc.ToDictionary();
                var uid = doc.Id;

                // Try to get verification data
                verificationMap.TryGetValue(uid, out var verificationData);

                var department = verificationData?.GetValueOrDefault("department")?.ToString()
                    ?? data.GetValueOrDefault("department")?.ToString()
                    ?? data.GetValueOrDefault("employerName")?.ToString()
                    ?? "N/A";

                var submittedAt = verificationData?.GetValueOrDefault("submittedAt") is Timestamp ts
                    ? ts.ToDateTime().ToString("yyyy-MM-dd")
                    : "N/A";

                return new UserSummary
                {
                    Uid = uid,
                    Name = data.GetValueOrDefault("name")?.ToString() ?? "",
                    Surname = data.GetValueOrDefault("surname")?.ToString() ?? "",
                    EmployeeId = data.GetValueOrDefault("southAfricanId")?.ToString() ?? "N/A",
                    Role = data.GetValueOrDefault("role")?.ToString()?.ToUpper() ?? "UNKNOWN",
                    Department = department,
                    Status = "Active",
                    LastLogin = submittedAt
                };
            }).ToList();

            return View(users);
        }//End User Management

        //Edit User HTTP GET AND POST
        [HttpGet]
public async Task<IActionResult> EditUser(string uid)
{
    if (string.IsNullOrEmpty(uid)) return RedirectToAction("UserManagement");

    var doc = await _firestore.Collection("users").Document(uid).GetSnapshotAsync();
    if (!doc.Exists) return RedirectToAction("UserManagement");

    var data = doc.ToDictionary();

    var model = new UserSummary
    {
        Uid = uid,
        Name = data.GetValueOrDefault("name")?.ToString() ?? "",
        Surname = data.GetValueOrDefault("surname")?.ToString() ?? "",
        EmployeeId = data.GetValueOrDefault("southAfricanId")?.ToString() ?? "N/A",
        Role = data.GetValueOrDefault("role")?.ToString()?.ToUpper() ?? "UNKNOWN",
        Department = data.GetValueOrDefault("department")?.ToString() ?? data.GetValueOrDefault("employerName")?.ToString() ?? "N/A",
        Status = "Active",
        LastLogin = data.GetValueOrDefault("lastLogin") is Timestamp ts ? ts.ToDateTime().ToString("yyyy-MM-dd") : "N/A"
    };

    return View(model);
}

[HttpPost]
public async Task<IActionResult> EditUser(UserSummary model)
{
    if (!ModelState.IsValid) return View(model);

    var updates = new Dictionary<string, object>
    {
        { "name", model.Name },
        { "surname", model.Surname },
        { "southAfricanId", model.EmployeeId },
        { "role", model.Role.ToLower() },
        { "department", model.Department }
    };

    await _firestore.Collection("users").Document(model.Uid).UpdateAsync(updates);

    TempData["Message"] = "User details updated successfully.";
    return RedirectToAction("UserManagement");
}


        //System Analytics
        public async Task<IActionResult> SystemAnalytics()
        {
            var verifications = await _firestore.Collection("verifications").GetSnapshotAsync();

            int totalEmployees = verifications.Count;
            int verifiedCount = 0;
            int rejectedCount = 0;
            double totalSavings = 0;

            Dictionary<string, (int verified, int total)> departmentStats = new();

            foreach (var doc in verifications.Documents)
            {
                string status = doc.TryGetValue("status", out string s) ? s.ToLower() : "";
                string department = doc.TryGetValue("department", out string d) ? d : "Unknown";

                if (!departmentStats.ContainsKey(department))
                    departmentStats[department] = (0, 0);

                departmentStats[department] = (
                    departmentStats[department].verified + (status == "approved" ? 1 : 0),
                    departmentStats[department].total + 1
                );

                if (status == "approved") verifiedCount++;
                else if (status == "rejected")
                {
                    rejectedCount++;
                    if (departmentSalaries.TryGetValue(department, out double salary))
                        totalSavings += salary;
                    else
                        totalSavings += 35000; // fallback average
                }
            }

            double verificationRate = totalEmployees > 0
                ? ((double)verifiedCount / totalEmployees) * 100
                : 0;

            ViewBag.TotalEmployees = totalEmployees;
            ViewBag.VerificationRate = Math.Round(verificationRate, 1);
            ViewBag.GhostEmployees = rejectedCount;
            ViewBag.PotentialSavings = $"R{Math.Round(totalSavings, 0):N0}";
            ViewBag.DepartmentStats = departmentStats;

            return View();
        }//End System Analytics

        //Audit Logs
        public async Task<IActionResult> AuditLogs()
        {
            try
            {
                var collection = _firestore.Collection("audit_logs");
                QuerySnapshot snapshot = await collection.GetSnapshotAsync();

                if (snapshot.Count == 0)
                {
                    TempData["Message"] = "No audit logs found.";
                    return View(new List<AuditLogEntry>());
                }

                var logs = snapshot.Documents.Select(doc =>
                {
                    var data = doc.ToDictionary();
                    return new AuditLogEntry
                    {
                        Id = doc.Id,
                        Action = data.GetValueOrDefault("action")?.ToString() ?? "",
                        FullName = data.GetValueOrDefault("fullName")?.ToString() ?? "",
                        EmployeeId = data.GetValueOrDefault("employeeUid")?.ToString() ?? "",
                        IdNumber = data.GetValueOrDefault("idNumber")?.ToString() ?? "",
                        EmployeeEmail = data.GetValueOrDefault("employeeEmail")?.ToString() ?? "",
                        HrEmail = data.GetValueOrDefault("hrEmail")?.ToString() ?? "",
                        Status = data.GetValueOrDefault("action")?.ToString() ?? "",
                        Timestamp = data.GetValueOrDefault("timestamp") is Timestamp ts ? ts.ToDateTime().ToString("yyyy-MM-dd HH:mm") : "N/A"
                    };
                }).ToList();

                return View(logs);
            }
            catch (Exception ex)
            {
                TempData["Message"] = $"Error: {ex.Message}";
                return View(new List<AuditLogEntry>());
            }
        }

        //End Audit Logs




        //System Settings
        public IActionResult SystemSettings()
        {
            return View();
        }//End System Settings

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> ChangePassword(string currentPassword, string newPassword, string confirmPassword)
        {
            if (string.IsNullOrWhiteSpace(currentPassword) || string.IsNullOrWhiteSpace(newPassword))
            {
                TempData["Error"] = "All password fields are required.";
                return RedirectToAction("SystemSettings");
            }

            if (newPassword.Length < 6)
            {
                TempData["Error"] = "The new password must contain at least 6 characters.";
                return RedirectToAction("SystemSettings");
            }

            if (!string.Equals(newPassword, confirmPassword, StringComparison.Ordinal))
            {
                TempData["Error"] = "The new passwords do not match.";
                return RedirectToAction("SystemSettings");
            }

            var email = User.FindFirst(ClaimTypes.Name)?.Value;
            if (string.IsNullOrEmpty(email))
            {
                TempData["Error"] = "Unable to identify the signed-in administrator.";
                return RedirectToAction("SystemSettings");
            }

            var error = await _firebaseAuth.ChangePasswordAsync(email, currentPassword, newPassword);
            if (error != null)
            {
                TempData["Error"] = error;
                return RedirectToAction("SystemSettings");
            }

            TempData["Message"] = "Password changed successfully.";
            return RedirectToAction("SystemSettings");
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> DeleteUser(string uid)
        {
            if (string.IsNullOrWhiteSpace(uid))
            {
                TempData["Message"] = "A valid user ID is required.";
                return RedirectToAction("UserManagement");
            }

            var currentUid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.Equals(uid, currentUid, StringComparison.OrdinalIgnoreCase))
            {
                TempData["Message"] = "You cannot delete the currently signed-in administrator.";
                return RedirectToAction("UserManagement");
            }

            await FirebaseAuth.DefaultInstance.DeleteUserAsync(uid);
            await _firestore.Collection("users").Document(uid).DeleteAsync();

            TempData["Message"] = "User deleted successfully.";
            return RedirectToAction("UserManagement");
        }

        //Document Verification
        public async Task<IActionResult> DocumentVerification()
        {
            var allDocs = new List<UploadedDocumentViewModel>();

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
                    { "feedback", string.IsNullOrWhiteSpace(feedback) ? "Reviewed by administrator" : feedback.Trim() },
                    { "reviewedAt", Timestamp.GetCurrentTimestamp() },
                    { "reviewedBy", User.FindFirst(ClaimTypes.Name)?.Value ?? "Administrator" }
                });

            TempData["Message"] = $"Document marked as {status}.";
            return RedirectToAction("DocumentVerification");
        }

        //Verification Management
        public async Task<IActionResult> VerificationManagement()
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
        }//End Verification Management

        //Send Notification
        [HttpPost]
        public async Task<IActionResult> SendNotification(string RecipientRole, string Message)
        {
            var senderUid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var senderEmail = User.FindFirst(ClaimTypes.Name)?.Value ?? "unknown@example.com";

            if (string.IsNullOrEmpty(RecipientRole) || string.IsNullOrEmpty(Message))
            {
                TempData["Error"] = "Recipient and message are required.";
                return RedirectToAction("NotificationManagement");
            }

            // Fetch all users with the specified role
            QuerySnapshot snapshot = await _firestore.Collection("users")
                .WhereEqualTo("role", RecipientRole.ToLower())
                .GetSnapshotAsync();

            foreach (var doc in snapshot.Documents)
            {
                var data = doc.ToDictionary();
                var recipientUid = doc.Id;
                var recipientEmail = data.GetValueOrDefault("email")?.ToString() ?? "";

                await _firestore.Collection("notifications").AddAsync(new Dictionary<string, object>
        {
            { "recipientUid", recipientUid },
            { "recipientEmail", recipientEmail },
            { "recipientRole", RecipientRole },
            { "message", Message },
            { "status", "Pending" },
            { "timestamp", Timestamp.GetCurrentTimestamp() },
            { "from", senderEmail }
        });
            }

            TempData["Success"] = "Notification sent to all " + RecipientRole + "s.";
            return RedirectToAction("NotificationManagement");
        }//End Send Notification

        //Notification Management
        public async Task<IActionResult> NotificationManagement()
        {
            var snapshot = await _firestore.Collection("notifications")
                .OrderByDescending("timestamp")
                .GetSnapshotAsync();

            var notifications = snapshot.Documents.Select(doc =>
            {
                var data = doc.ToDictionary();
                return new NotificationEntry
                {
                    Message = data.GetValueOrDefault("message")?.ToString() ?? "",
                    RecipientEmail = data.GetValueOrDefault("recipientEmail")?.ToString() ?? "Unknown",
                    RecipientRole = data.GetValueOrDefault("recipientRole")?.ToString() ?? "Unknown",
                    Status = data.GetValueOrDefault("status")?.ToString() ?? "Pending",
                    SentOn = data.GetValueOrDefault("timestamp") is Timestamp ts ? ts.ToDateTime().ToString("yyyy-MM-dd HH:mm") : "N/A",
                    From = data.GetValueOrDefault("from")?.ToString() ?? "Unknown"
                };
            }).ToList();

            return View(notifications);
        }
        //End Notification Management

        //Support Request
        public async Task<IActionResult> SupportRequests()
        {
            var allRequests = new List<SupportRequest>();

            var collections = new[] { "support_requests", "hr_support_requests" };

            foreach (var collectionName in collections)
            {
                var snapshot = await _firestore.Collection(collectionName)
                    .OrderByDescending("timestamp")
                    .GetSnapshotAsync();

                var requests = snapshot.Documents.Select(doc =>
                {
                    var data = doc.ToDictionary();
                    return new SupportRequest
                    {
                        Id = doc.Id,
                        Name = data.GetValueOrDefault("name")?.ToString() ?? "Unknown",
                        Role = collectionName == "hr_support_requests" ? "HR" : "Employee",
                        Message = data.GetValueOrDefault("message")?.ToString() ?? "",
                        Status = data.GetValueOrDefault("status")?.ToString() ?? "Open",
                        Timestamp = data.GetValueOrDefault("timestamp") is Timestamp ts ? ts.ToDateTime().ToString("yyyy-MM-dd HH:mm") : "N/A",
                        CollectionName = collectionName
                    };
                });

                allRequests.AddRange(requests);
            }

            return View(allRequests);
        }
        //End Support Request

        //View Support Request
        [HttpGet]
        public async Task<IActionResult> ViewSupportRequest(string id, string collection)
        {
            if (string.IsNullOrEmpty(id) || string.IsNullOrEmpty(collection))
            {
                TempData["Error"] = "Missing request details.";
                return RedirectToAction("SupportRequests");
            }

            var docRef = _firestore.Collection(collection).Document(id);
            var snapshot = await docRef.GetSnapshotAsync();

            if (!snapshot.Exists)
            {
                TempData["Error"] = "Support request not found.";
                return RedirectToAction("SupportRequests");
            }

            var data = snapshot.ToDictionary();
            var model = new SupportRequest
            {
                Id = id,
                Name = data.GetValueOrDefault("name")?.ToString() ?? "Unknown",
                Role = data.GetValueOrDefault("role")?.ToString()?.ToUpper() ?? (collection == "hr_support_requests" ? "HR" : "Employee"),
                Message = data.GetValueOrDefault("message")?.ToString() ?? "",
                Status = data.GetValueOrDefault("status")?.ToString() ?? "Open",
                Timestamp = data.GetValueOrDefault("timestamp") is Timestamp ts ? ts.ToDateTime().ToString("yyyy-MM-dd HH:mm") : "N/A",
                Response = data.GetValueOrDefault("response")?.ToString() ?? "",
                CollectionName = collection
            };

            return View(model);
        }
        [HttpPost]
        public async Task<IActionResult> ViewSupportRequest(SupportRequest model)
        {
            if (string.IsNullOrEmpty(model.CollectionName) || string.IsNullOrEmpty(model.Id))
            {
                TempData["Error"] = "Missing request details.";
                return RedirectToAction("SupportRequests");
            }

            // Update the support request with response and status
            var updates = new Dictionary<string, object>
    {
        { "response", model.Response },
        { "status", "Resolved" }
    };

            var docRef = _firestore.Collection(model.CollectionName).Document(model.Id);
            await docRef.UpdateAsync(updates);

            // Fetch original request data to get recipient info
            var snapshot = await docRef.GetSnapshotAsync();
            var data = snapshot.ToDictionary();

            var recipientUid = data.GetValueOrDefault("uid")?.ToString() ?? "";
            var recipientEmail = data.GetValueOrDefault("email")?.ToString() ?? "";
            var senderEmail = User.FindFirst(ClaimTypes.Name)?.Value ?? "admin@system.local";

            // Create notification
            if (!string.IsNullOrEmpty(recipientUid) && !string.IsNullOrEmpty(recipientEmail))
            {
                var notification = new Dictionary<string, object>
        {
            { "recipientUid", recipientUid },
            { "recipientEmail", recipientEmail },
            { "recipientRole", model.Role },
            { "message", $"Your support request has been responded to: {model.Response}" },
            { "status", "Delivered" },
            { "timestamp", Timestamp.GetCurrentTimestamp() },
            { "from", senderEmail }
        };

                await _firestore.Collection("notifications").AddAsync(notification);
            }

            TempData["Message"] = "Response submitted and notification sent.";
            return RedirectToAction("SupportRequests");
        }
        //End View Support Request



        //View Request
        public async Task<IActionResult> ViewRequest(string uid)
        {
            var docRef = _firestore.Collection("verifications").Document(uid);
            var snapshot = await docRef.GetSnapshotAsync();

            if (!snapshot.Exists)
            {
                TempData["Error"] = "Verification record not found.";
                return RedirectToAction("VerificationManagement");
            }

            var data = snapshot.ToDictionary();

            var model = new EmployeeVerificationViewModel
            {
                employeeUid = data.GetValueOrDefault("uid")?.ToString() ?? "",
                fullName = data.GetValueOrDefault("fullName")?.ToString() ?? "",
                idNumber = data.GetValueOrDefault("idNumber")?.ToString() ?? "",
                department = data.GetValueOrDefault("department")?.ToString() ?? "",
                position = data.GetValueOrDefault("position")?.ToString() ?? "",
                status = data.GetValueOrDefault("status")?.ToString() ?? "Unverified",
                submittedAt = data.GetValueOrDefault("submittedAt") is Timestamp ts ? ts.ToDateTime() : null,
                
            };

            return View(model);
        }//End View Request

        //Request Documents
        [HttpPost]
        public async Task<IActionResult> RequestDocuments(string uid)
        {
            var hrUid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var hrEmail = User.FindFirst(ClaimTypes.Name)?.Value ?? "unknown@example.com";

            var docRef = _firestore.Collection("verifications").Document(uid);
            var snapshot = await docRef.GetSnapshotAsync();

            if (!snapshot.Exists)
            {
                TempData["Error"] = "Verification record not found.";
                return RedirectToAction("VerificationManagement");
            }

            var data = snapshot.ToDictionary();
            var employeeEmail = data.GetValueOrDefault("email")?.ToString() ?? "";

            // Send notification to employee
            await _firestore.Collection("notifications").AddAsync(new Dictionary<string, object>
    {
        { "recipientUid", uid },
        { "recipientEmail", employeeEmail },
        { "type", "Document Request" },
        { "message", "Additional documents are required to complete your verification." },
        { "timestamp", Timestamp.GetCurrentTimestamp() },
        { "from", hrEmail }
    });

            TempData["Success"] = "Document request sent to employee.";
            return RedirectToAction("VerificationManagement");
        }//End Request Documents

        //Approve Request 
        [HttpPost]
        public async Task<IActionResult> ApproveRequest(string uid)
        {
            var adminUid = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value ?? "";
            var adminEmail = User.FindFirst(System.Security.Claims.ClaimTypes.Name)?.Value ?? "unknown@example.com";

            var docRef = _firestore.Collection("verifications").Document(uid);
            var snapshot = await docRef.GetSnapshotAsync();

            if (!snapshot.Exists)
            {
                TempData["Error"] = "Verification record not found.";
                return RedirectToAction("VerificationManagement");
            }

            var data = snapshot.ToDictionary();

            await docRef.UpdateAsync(new Dictionary<string, object> {
        { "status", "Approved" }
    });

            await _firestore.Collection("audit_logs").AddAsync(new Dictionary<string, object> {
        { "hrUid", adminUid },
        { "hrEmail", adminEmail },
        { "employeeUid", uid },
        { "employeeEmail", data.GetValueOrDefault("email") ?? "" },
        { "fullName", data.GetValueOrDefault("fullName") ?? "" },
        { "idNumber", data.GetValueOrDefault("idNumber") ?? "" },
        { "action", "Approved" },
        { "reason", "" },
        { "timestamp", Timestamp.GetCurrentTimestamp() }
    });

            TempData["Success"] = "Verification approved.";
            return RedirectToAction("VerificationManagement");
        }// End Approve Request

        //Reject Request
        [HttpPost]
        public async Task<IActionResult> RejectRequest(string uid)
        {
            var adminUid = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value ?? "";
            var adminEmail = User.FindFirst(System.Security.Claims.ClaimTypes.Name)?.Value ?? "unknown@example.com";

            var docRef = _firestore.Collection("verifications").Document(uid);
            var snapshot = await docRef.GetSnapshotAsync();

            if (!snapshot.Exists)
            {
                TempData["Error"] = "Verification record not found.";
                return RedirectToAction("VerificationManagement");
            }

            var data = snapshot.ToDictionary();

            await docRef.UpdateAsync(new Dictionary<string, object> {
        { "status", "Rejected" }
    });

            await _firestore.Collection("audit_logs").AddAsync(new Dictionary<string, object> {
        { "hrUid", adminUid },
        { "hrEmail", adminEmail },
        { "employeeUid", uid },
        { "employeeEmail", data.GetValueOrDefault("email") ?? "" },
        { "fullName", data.GetValueOrDefault("fullName") ?? "" },
        { "idNumber", data.GetValueOrDefault("idNumber") ?? "" },
        { "action", "Rejected" },
        { "reason", "" },
        { "timestamp", Timestamp.GetCurrentTimestamp() }
    });

            TempData["Success"] = "Verification rejected.";
            return RedirectToAction("VerificationManagement");
        }//End Reject Request

        //Verification Reports
        [HttpGet]
        public async Task<IActionResult> VerificationReports()
        {
            var snapshot = await _firestore.Collection("verifications").GetSnapshotAsync();

            var reports = snapshot.Documents.Select(doc =>
            {
                var data = doc.ToDictionary();
                return new EmployeeVerificationViewModel
                {
                    fullName = data.GetValueOrDefault("fullName")?.ToString() ?? "",
                    
                    employeeUid = data.GetValueOrDefault("uid")?.ToString() ?? "Unknown",
                    department = data.GetValueOrDefault("department")?.ToString() ?? "Unknown",
                    position = data.GetValueOrDefault("position")?.ToString() ?? "Unknown",
                    status = data.GetValueOrDefault("status")?.ToString() ?? "Unverified",
                    submittedAt = data.GetValueOrDefault("submittedAt") is Timestamp ts ? ts.ToDateTime() : null
                };
            }).ToList();

            return View(reports);
        }//End Verifications Report

        //Ghost Employee Analysis
        [HttpGet]
        public async Task<IActionResult> GhostEmployeeAnalysis()
        {
            var snapshot = await _firestore.Collection("verifications").GetSnapshotAsync();

            var ghosts = snapshot.Documents
                .Where(doc => doc.ContainsField("status") && doc.GetValue<string>("status") == "Rejected")
                .Select(doc =>
                {
                    var data = doc.ToDictionary();
                    return new EmployeeVerificationViewModel
                    {
                        fullName = data.GetValueOrDefault("fullName")?.ToString() ?? "",
                        employeeUid = doc.Id,
                        department = data.GetValueOrDefault("department")?.ToString() ?? "Unknown",
                        position = data.GetValueOrDefault("position")?.ToString() ?? "Unknown",
                        status = "Rejected",
                        submittedAt = data.GetValueOrDefault("submittedAt") is Timestamp ts ? ts.ToDateTime() : null
                    };
                }).ToList();

            ViewBag.TotalGhosts = ghosts.Count;
            ViewBag.PotentialSavings = ghosts.Count * 38000; // Example: R38,000 per ghost

            return View(ghosts);
        }//End Ghost Employee Analysis

        //Compliance Reports
        [HttpGet]
        public async Task<IActionResult> ComplianceReports()
        {
            var snapshot = await _firestore.Collection("verifications").GetSnapshotAsync();

            var reports = snapshot.Documents.Select(doc =>
            {
                var data = doc.ToDictionary();
                return new EmployeeVerificationViewModel
                {
                    fullName = data.GetValueOrDefault("fullName")?.ToString() ?? "",
                    employeeUid = doc.Id,
                    department = data.GetValueOrDefault("department")?.ToString() ?? "Unknown",
                    position = data.GetValueOrDefault("position")?.ToString() ?? "Unknown",
                    status = data.GetValueOrDefault("status")?.ToString() ?? "Unverified",
                    submittedAt = data.GetValueOrDefault("submittedAt") is Timestamp ts ? ts.ToDateTime() : null
                };
            }).ToList();

            return View(reports);
        }//End Compliance Reports
    }
}
