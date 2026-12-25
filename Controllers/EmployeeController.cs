using EmployeeVerificationSystem.Models;
using Google.Cloud.Firestore;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace EmployeeVerificationSystem.Controllers
{
    [Authorize(Roles = "employee")]
    public class EmployeeController : Controller
    {
        private readonly FirestoreDb _firestore;
        public EmployeeController(FirestoreDb firestore)
        {
            _firestore = firestore;
        }

        //Upload Documents
        [HttpGet]
        public async Task<IActionResult> UploadDocuments()
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";

            var docTasks = new[]
            {
        _firestore.Collection("uploaded_documents").Document(uid).Collection("documents").Document("id_document").GetSnapshotAsync(),
        _firestore.Collection("uploaded_documents").Document(uid).Collection("documents").Document("employment_contract").GetSnapshotAsync(),
        _firestore.Collection("uploaded_documents").Document(uid).Collection("documents").Document("proof_of_residence").GetSnapshotAsync(),
        _firestore.Collection("uploaded_documents").Document(uid).Collection("documents").Document("academic_transcript").GetSnapshotAsync(),
        _firestore.Collection("uploaded_documents").Document(uid).Collection("documents").Document("certificates").GetSnapshotAsync()
    };

            var results = await Task.WhenAll(docTasks);

            ViewBag.IdDocument = results[0].Exists ? results[0].ToDictionary() : null;
            ViewBag.EmploymentContract = results[1].Exists ? results[1].ToDictionary() : null;
            ViewBag.ProofOfResidence = results[2].Exists ? results[2].ToDictionary() : null;
            ViewBag.AcademicTranscript = results[3].Exists ? results[3].ToDictionary() : null;
            ViewBag.Certificates = results[4].Exists ? results[4].ToDictionary() : null;

            return View();
        }
        //End Upload Documents

        //Save Documents Async
        private async Task<bool> SaveDocumentAsync(string uid, string name, string docKey, IFormFile file, string label)
        {
            var allowedExtensions = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
            {
                ".pdf", ".jpg", ".jpeg", ".png"
            };

            if (file == null || file.Length == 0 || file.Length > 5 * 1024 * 1024)
                return false;

            var originalName = Path.GetFileName(file.FileName);
            var extension = Path.GetExtension(originalName);
            if (!allowedExtensions.Contains(extension))
                return false;

            var uploadDirectory = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "uploads", uid, docKey);
            Directory.CreateDirectory(uploadDirectory);

            var storedName = $"{DateTime.UtcNow:yyyyMMddHHmmssfff}-{Guid.NewGuid():N}{extension.ToLowerInvariant()}";
            var fullPath = Path.Combine(uploadDirectory, storedName);
            await using (var stream = new FileStream(fullPath, FileMode.CreateNew, FileAccess.Write, FileShare.None))
            {
                await file.CopyToAsync(stream);
            }

            var relativePath = $"/uploads/{Uri.EscapeDataString(uid)}/{Uri.EscapeDataString(docKey)}/{Uri.EscapeDataString(storedName)}";
            var metadata = new Dictionary<string, object>
            {
                { "documentType", label },
                { "fileName", originalName },
                { "storedFileName", storedName },
                { "downloadUrl", relativePath },
                { "status", "Uploaded" },
                { "uploadedBy", name },
                { "uploadDate", Timestamp.FromDateTime(DateTime.UtcNow) },
                { "feedback", "Pending review" }
            };

            await _firestore.Collection("uploaded_documents")
                .Document(uid)
                .Collection("documents")
                .Document(docKey)
                .SetAsync(metadata, SetOptions.MergeAll);

            return true;
        }
        //End Save Documents Async

        //Upload ID Document
        [HttpPost]
        public async Task<IActionResult> UploadIdDocument(IFormFile idDocument)
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var name = User.FindFirst("Name")?.Value ?? "";

            if (await SaveDocumentAsync(uid, name, "id_document", idDocument, "South African ID or Passport"))
                TempData["Success"] = "ID document uploaded successfully.";
            else
                TempData["Error"] = "Invalid file or size exceeds 5MB.";

            return RedirectToAction("UploadDocuments");
        }//End Upload ID Document


        //Upload Employee Contract
        [HttpPost]
        public async Task<IActionResult> UploadEmploymentContract(IFormFile employmentContract)
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var name = User.FindFirst("Name")?.Value ?? "";

            if (await SaveDocumentAsync(uid, name, "employment_contract", employmentContract, "Employment Contract"))
                TempData["Success"] = "Employment contract uploaded successfully.";
            else
                TempData["Error"] = "Invalid file or size exceeds 5MB.";

            return RedirectToAction("UploadDocuments");
        }//End Upload Employee Contract

        //Upload Proof of Residence
        [HttpPost]
        public async Task<IActionResult> UploadProofOfResidence(IFormFile proofOfResidence)
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var name = User.FindFirst("Name")?.Value ?? "";

            if (await SaveDocumentAsync(uid, name, "proof_of_residence", proofOfResidence, "Proof of Residence"))
                TempData["Success"] = "Proof of residence uploaded successfully.";
            else
                TempData["Error"] = "Invalid file or size exceeds 5MB.";

            return RedirectToAction("UploadDocuments");
        }//End Upload Proof of Residence

        //Upload Academic Transcript
        [HttpPost]
        public async Task<IActionResult> UploadAcademicTranscript(IFormFile academicTranscript)
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var name = User.FindFirst("Name")?.Value ?? "";

            if (await SaveDocumentAsync(uid, name, "academic_transcript", academicTranscript, "Academic Transcript"))
                TempData["Success"] = "Academic transcript uploaded successfully.";
            else
                TempData["Error"] = "Invalid file or size exceeds 5MB.";

            return RedirectToAction("UploadDocuments");
        }//End Upload Academic Transcript

        //Upload Certificates
        [HttpPost]
        public async Task<IActionResult> UploadCertificates(IFormFile certificates)
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var name = User.FindFirst("Name")?.Value ?? "";

            if (await SaveDocumentAsync(uid, name, "certificates", certificates, "Certificates"))
                TempData["Success"] = "Certificates uploaded successfully.";
            else
                TempData["Error"] = "Invalid file or size exceeds 5MB.";

            return RedirectToAction("UploadDocuments");
        }//End Upload Certificates

        //View Status 
        [HttpGet]
        public async Task<IActionResult> ViewStatus()
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
            var name = User.FindFirst("Name")?.Value ?? "";
            var surname = User.FindFirst("Surname")?.Value ?? "";

            var model = new VerificationStatusViewModel
            {
                fullName = $"{name} {surname}",
                employeeUid = uid,
                ReferenceId = uid,
                Status = "Unverified", // default fallback
                SubmittedAt = null,
                EstimatedCompletion = null
            };

            // Query by field instead of document ID
            var snapshot = await _firestore.Collection("verifications")
                .WhereEqualTo("uid", uid)
                .GetSnapshotAsync();

            if (snapshot.Documents.Count > 0)
            {
                var data = snapshot.Documents[0].ToDictionary();

                // Safely extract status
                if (data.TryGetValue("status", out var statusObj))
                {
                    model.Status = statusObj?.ToString() ?? "Pending";
                }

                // Match Firestore field name: submitted_at
                if (data.TryGetValue("submitted_at", out var submittedObj) && submittedObj is Timestamp ts)
                {
                    model.SubmittedAt = ts.ToDateTime();
                    model.EstimatedCompletion = model.SubmittedAt?.AddDays(3);
                }
            }

            return View(model);
        }
        //End View Status

        //Submit Verification
        [HttpPost]
        public async Task<IActionResult> SubmitVerification(
            string FullName,
            string CountryOfOrigin,
            string SouthAfricanId,
            string Department,
            string Position)
        {
            try
            {
                var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? Guid.NewGuid().ToString();

                var submittedAt = Timestamp.FromDateTime(DateTime.UtcNow);
                var data = new Dictionary<string, object>
                {
                    { "uid", uid },
                    { "fullName", FullName },
                    { "country", CountryOfOrigin },
                    { "idNumber", SouthAfricanId },
                    { "department", Department },
                    { "position", Position },
                    { "status", "Pending" },
                    { "submittedAt", submittedAt },
                    { "submitted_at", submittedAt }
                };

                await _firestore.Collection("verifications")
                    .Document(uid)
                    .SetAsync(data, SetOptions.Overwrite);

                TempData["Message"] = "Verification submitted successfully!";
                return RedirectToAction("ViewStatus");
            }
            catch (Exception ex)
            {
                TempData["Error"] = $"Error submitting verification: {ex.Message}";
                return View();
            }
        }


        public IActionResult SubmitVerification()
        {
            return View();


        }//End Submit Verification

        //Support Request
        [HttpGet]
        public IActionResult Support() => View(new SupportRequestViewModel());


        [HttpPost]
        public async Task<IActionResult> Support(SupportRequestViewModel model)
        {
            if (!ModelState.IsValid)
                return View("Support", model);

            try
            {
                var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";
                var name = User.FindFirst("Name")?.Value ?? "Unknown";
                var email = User.FindFirst(ClaimTypes.Name)?.Value ?? "unknown@example.com";
                var role = User.FindFirst(ClaimTypes.Role)?.Value ?? "Employee";

                var data = new Dictionary<string, object>
        {
            { "uid", uid },
            { "name", name },
            { "email", email },
            { "role", role },
            { "message", model.Message },
            { "timestamp", Timestamp.GetCurrentTimestamp() },
            { "status", "Open" }
        };

                await _firestore.Collection("support_requests").AddAsync(data);

                TempData["Success"] = "Your support request has been submitted successfully.";
                return RedirectToAction("Support");
            }
            catch (Exception ex)
            {
                TempData["Error"] = $"Error submitting request: {ex.Message}";
                return View("Support", model);
            }
        }
        //End Support

        //Notifications
        [HttpGet]
        public async Task<IActionResult> Notifications()
        {
            var uid = User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "";

            var snapshot = await _firestore.Collection("notifications")
                .WhereEqualTo("recipientUid", uid)
                .OrderByDescending("timestamp")
                .GetSnapshotAsync();

            var notifications = snapshot.Documents.Select(doc =>
            {
                var data = doc.ToDictionary();
                return new EmployeeNotification
                {
                    Id = doc.Id,
                    Title = data.GetValueOrDefault("title")?.ToString() ?? "Notification",
                    Message = data.GetValueOrDefault("message")?.ToString() ?? "",
                    Status = data.GetValueOrDefault("status")?.ToString() ?? "Info",
                    Priority = data.GetValueOrDefault("priority")?.ToString() ?? "Normal",
                    Action = data.GetValueOrDefault("action")?.ToString() ?? "",
                    Timestamp = data.GetValueOrDefault("timestamp") is Timestamp ts ? ts.ToDateTime().ToString("yyyy-MM-dd HH:mm") : "N/A",
                    From = data.GetValueOrDefault("from")?.ToString() ?? "System"
                };
            }).ToList();

            ViewBag.Name = User.FindFirst("Name")?.Value ?? "";
            ViewBag.Surname = User.FindFirst("Surname")?.Value ?? "";
            ViewBag.EmployeeNumber = User.FindFirst("EmployeeNumber")?.Value ?? "";

            return View(notifications);
        }
    }//End Notifications
    }
