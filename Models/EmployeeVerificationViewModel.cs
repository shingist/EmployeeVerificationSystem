namespace EmployeeVerificationSystem.Models
{
    public class EmployeeVerificationViewModel
    {
        public string fullName { get; set; }
        public string idNumber { get; set; }
       
        public string employeeUid { get; set; }
        public string department { get; set; }
        public string position { get; set; }
        public string status { get; set; }
        public DateTime? submittedAt { get; set; }
    }
}
