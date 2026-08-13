namespace EmployeeVerificationSystem.Models
{
    public class UploadedDocumentViewModel
    {
        public string Uid { get; set; }
        public string DocumentKey { get; set; }
        public string DocumentType { get; set; }
        public string FileName { get; set; }
        public string Status { get; set; }
        public string UploadedBy { get; set; }
        public string UploadDate { get; set; }
        public string Feedback { get; set; }
    }

}
