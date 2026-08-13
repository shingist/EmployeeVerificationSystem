namespace EmployeeVerificationSystem.Models
{
    public class UserSummary
    {
        public string Uid { get; set; } = "";
        public string Name { get; set; } = "";
        public string Surname { get; set; } = "";
        public string EmployeeId { get; set; } = "N/A";
        public string Role { get; set; } = "UNKNOWN";
        public string Department { get; set; } = "N/A";
        public string Status { get; set; } = "Active";
        public string LastLogin { get; set; } = "N/A";
    }
}
