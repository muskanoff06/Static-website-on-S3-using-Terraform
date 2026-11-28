1. Create an S3 bucket

resource "aws_s3_bucket" "s3" {
  bucket = var.bucket_name
}

variable "bucket_name" {
  default = "mybucketproject"
}

=============================================

2. Configure bucket ownership
resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.s3.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}
=========================================

3. Allow public access to the bucket
resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.s3.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

=======================================

4. Set bucket ACL to public-read
resource "aws_s3_bucket_acl" "example" {
  depends_on = [
    aws_s3_bucket_ownership_controls.example,
    aws_s3_bucket_public_access_block.example,
  ]

  bucket = aws_s3_bucket.s3.id
  acl    = "public-read"
}

=======================================

5. Upload index.html
resource "aws_s3_object" "index" {
  key          = "index.html"
  bucket       = aws_s3_bucket.s3.id
  source       = "index.html"
  acl          = "public-read"
  content_type = "text/html"
}

==================================

6. Upload error.html
resource "aws_s3_object" "error" {
  key          = "error.html"
  bucket       = aws_s3_bucket.s3.id
  source       = "error.html"
  acl          = "public-read"
  content_type = "text/html"
}

==================================

7. Upload profile.png
resource "aws_s3_object" "profile" {
  key    = "profile.png"
  bucket = aws_s3_bucket.s3.id
  source = "profile.png"
  acl    = "public-read"
}

==================================

8. Configure static website hosting
resource "aws_s3_bucket_website_configuration" "example" {
  bucket = aws_s3_bucket.s3.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }

  depends_on = [aws_s3_bucket_acl.example]
}
