resource "aws_kms_key" "signing" {
  description             = "CAP01 ShopNest signing key"
  enable_key_rotation     = true
  deletion_window_in_days = 7
}
resource "aws_s3_bucket" "secrets" {
  bucket = "cap01-shopnest-secrets-${data.aws_caller_identity.current.account_id}"
}
resource "aws_s3_bucket_public_access_block" "secrets" {
  bucket                  = aws_s3_bucket.secrets.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_versioning" "secrets" {
  bucket = aws_s3_bucket.secrets.id
  versioning_configuration { status = "Enabled" }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "secrets" {
  bucket = aws_s3_bucket.secrets.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.signing.arn
    }
    bucket_key_enabled = true
  }
}
