namespace EmployeeVerificationSystem.Models
{
    public class VerificationStatusViewModel
    {
        public string fullName { get; set; }
        public string employeeUid { get; set; }
        public string ReferenceId { get; set; } 
        public string Status { get; set; } 

        public DateTime? SubmittedAt { get; set; }
        public DateTime? EstimatedCompletion { get; set; }
    }
}
