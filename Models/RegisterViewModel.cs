using System.ComponentModel.DataAnnotations;

namespace EmployeeVerificationSystem.Models
{
    public class RegisterViewModel
    {
        [Required(ErrorMessage = "Full Name and Surname is required.")]
        [Display(Name = "Name and Surname")]
        public string name { get; set; }

        [Required(ErrorMessage = "South African ID is required.")]
        [RegularExpression(@"^\d{13}$", ErrorMessage = "South African ID must be exactly 13 numeric digits.")]
        [Display(Name = "South African ID")]
        public string SouthAfricanID { get; set; }

        [Required(ErrorMessage = "Phone Number is required.")]
        [RegularExpression(@"^0\d{9}$", ErrorMessage = "Phone Number must be 10 digits and start with 0.")]
        [Display(Name = "Phone Number")]
        public string PhoneNumber { get; set; }

        [Required(ErrorMessage = "Email is required.")]
        [EmailAddress(ErrorMessage = "Please enter a valid email address.")]
        [Display(Name = "Email")]
        public string Email { get; set; }

        [Required(ErrorMessage = "Position is required.")]
        [Display(Name = "Position")]
        public string Position { get; set; }

        [Required(ErrorMessage = "Department is required.")]
        [Display(Name = "Department")]
        public string Department { get; set; }

        [Required(ErrorMessage = "System Role is required.")]
        [Display(Name = "System Role")]
        public string SystemRole { get; set; }

        [Required(ErrorMessage = "Password is required.")]
        [DataType(DataType.Password)]
        [StringLength(100, MinimumLength = 6, ErrorMessage = "Password must be at least 6 characters.")]
        [Display(Name = "Password")]
        public string Password { get; set; }

        [Required(ErrorMessage = "Confirm Password is required.")]
        [DataType(DataType.Password)]
        [Compare("Password", ErrorMessage = "Passwords do not match.")]
        [Display(Name = "Confirm Password")]
        public string ConfirmPassword { get; set; }
    }
}
