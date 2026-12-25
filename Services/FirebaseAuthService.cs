using FirebaseAdmin.Auth;
using Google.Cloud.Firestore;
using System.Text.Json;
using Google.Apis.Auth.OAuth2;
using Grpc.Auth;

namespace EmployeeVerificationSystem.Services
{
    public class FirebaseAuthService
    {
        private readonly IHttpClientFactory _httpFactory;
        private readonly string _apiKey;
        private readonly FirestoreDb _firestoreDb;

        public FirebaseAuthService(IHttpClientFactory httpFactory, IConfiguration config)
        {
            _httpFactory = httpFactory;
            _apiKey = config["Firebase:ApiKey"] ?? string.Empty;

            string projectId = config["Firebase:ProjectId"];
            string credentialPath = config["Firebase:ServiceAccountPath"];

            if (string.IsNullOrEmpty(credentialPath))
                throw new Exception("Firebase ServiceAccountPath is missing in configuration.");

            GoogleCredential credential = GoogleCredential.FromFile(credentialPath)
                .CreateScoped("https://www.googleapis.com/auth/cloud-platform");

            _firestoreDb = new FirestoreDbBuilder
            {
                ProjectId = projectId,
                ChannelCredentials = credential.ToChannelCredentials()
            }.Build();
        }

        // Create user
        public async Task<UserRecord> CreateUserAsync(string email, string password, string role, Dictionary<string, object>? otherData = null)
        {
            var args = new UserRecordArgs
            {
                Email = email,
                Password = password,
                EmailVerified = false,
                Disabled = false
            };

            var user = await FirebaseAuth.DefaultInstance.CreateUserAsync(args);

            var claims = new Dictionary<string, object?> { { "role", role.ToLower() } };
            await FirebaseAuth.DefaultInstance.SetCustomUserClaimsAsync(user.Uid, claims);

            string? employeeNumber = null;
            if (role.ToLower() == "employee")
                employeeNumber = await GenerateEmployeeNumberAsync();

            await SaveUserToFirestoreAsync(user.Uid, email, role.ToLower(), employeeNumber, otherData);

            return user;
        }

        private async Task SaveUserToFirestoreAsync(string uid, string email, string role, string? employeeNumber, Dictionary<string, object>? otherData)
        {
            var userDoc = _firestoreDb.Collection("users").Document(uid);

            var data = new Dictionary<string, object>
            {
                { "uid", uid },
                { "email", email },
                { "role", role },
                { "createdAt", Timestamp.GetCurrentTimestamp() }
            };

            if (!string.IsNullOrEmpty(employeeNumber))
                data["employeeNumber"] = employeeNumber;

            if (otherData != null)
            {
                foreach (var item in otherData)
                {
                    data[item.Key] = item.Value;
                }
            }

            await userDoc.SetAsync(data);
        }

        private async Task<string> GenerateEmployeeNumberAsync()
        {
            var employeesSnapshot = await _firestoreDb.Collection("users")
                .WhereEqualTo("role", "employee")
                .GetSnapshotAsync();

            int count = employeesSnapshot.Count + 1;
            return $"EMP{count.ToString().PadLeft(3, '0')}";
        }

        public async Task<FirebaseToken> VerifyIdTokenAsync(string idToken)
        {
            return await FirebaseAuth.DefaultInstance.VerifyIdTokenAsync(idToken);
        }

        public async Task<string?> ChangePasswordAsync(string email, string currentPassword, string newPassword)
        {
            var signIn = await SignInWithEmailPasswordAsync(email, currentPassword);
            if (signIn == null)
                return "The current password is incorrect.";

            var uid = signIn.RootElement.GetProperty("localId").GetString();
            if (string.IsNullOrEmpty(uid))
                return "Unable to identify the authenticated account.";

            await FirebaseAuth.DefaultInstance.UpdateUserAsync(new UserRecordArgs
            {
                Uid = uid,
                Password = newPassword
            });

            return null;
        }

        public async Task<JsonDocument?> SignInWithEmailPasswordAsync(string email, string password)
        {
            if (string.IsNullOrEmpty(_apiKey))
                throw new InvalidOperationException("Firebase API key is not configured.");

            var client = _httpFactory.CreateClient();
            var url = $"https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key={_apiKey}";

            var payload = new
            {
                email,
                password,
                returnSecureToken = true
            };

            var json = JsonSerializer.Serialize(payload);
            var response = await client.PostAsync(url, new StringContent(json, System.Text.Encoding.UTF8, "application/json"));
            var str = await response.Content.ReadAsStringAsync();

            return response.IsSuccessStatusCode ? JsonDocument.Parse(str) : null;
        }
    }
}
