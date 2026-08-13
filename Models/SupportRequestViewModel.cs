using System.ComponentModel.DataAnnotations;

namespace EmployeeVerificationSystem.Models
{
    using System.ComponentModel.DataAnnotations;

    public class SupportRequestViewModel
    {
        [Required(ErrorMessage = "Please describe your issue.")]
        public string Message { get; set; }
    }



}
