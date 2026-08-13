namespace EmployeeVerificationSystem.Models
{
    public class EmployeeNotification
    {
        public string Id { get; set; } = "";
        public string Title { get; set; } = "Notification";
        public string Message { get; set; } = "";
        public string Status { get; set; } = "Info";
        public string Priority { get; set; } = "Normal";
        public string Action { get; set; } = "";
        public string Timestamp { get; set; } = "N/A";
        public string From { get; set; } = "";
    }
}
