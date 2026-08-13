namespace EmployeeVerificationSystem.Models
{
    public class AuditLogEntry
    {
        public string Id { get; set; } = "";
        public string Action { get; set; } = "";
        public string FullName { get; set; } = "";
        public string EmployeeId { get; set; } = "";
        public string IdNumber { get; set; } = "";
        public string EmployeeEmail { get; set; } = "";
        public string HrEmail { get; set; } = "";
        public string Status { get; set; } = "";
        public string Reason { get; set; } = "";
        public string Timestamp { get; set; } = "";
    }
}
