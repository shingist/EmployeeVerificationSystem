namespace EmployeeVerificationSystem.Models
{
    public class NotificationEntry
    {
        public string Message { get; set; } = "";
        public string RecipientEmail { get; set; } = "";
        public string RecipientRole { get; set; } = "";
        public string Status { get; set; } = "Pending";
        public string SentOn { get; set; } = "N/A";
        public string From { get; set; } = "";
    }
}
