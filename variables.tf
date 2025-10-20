variable "bucket_name" {
  description = "The name for the S3 bucket."
  type        = string
}
variable "enable_versioning" {
  description = "Enable versioning for the bucket."
  type        = bool
}
variable "make_public" {
  description = "Make the bucket public."
  type        = bool
}