resource "aws_s3_bucket" "react_app" {
  bucket = "react-frontend-app-vv2"
}

# --- Ownership Controls ---
resource "aws_s3_bucket_ownership_controls" "react_app" {
  bucket = aws_s3_bucket.react_app.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# --- Block Public Access ---
resource "aws_s3_bucket_public_access_block" "react_app" {
  bucket = aws_s3_bucket.react_app.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- Website Hosting ---
resource "aws_s3_bucket_website_configuration" "react_app" {
  bucket = aws_s3_bucket.react_app.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

# --- CloudFront OAI ---
resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "OAI for React frontend"
}

# --- Bucket Policy (Allow CloudFront OAI only) ---
resource "aws_s3_bucket_policy" "allow_cloudfront" {
  bucket = aws_s3_bucket.react_app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCloudFrontServicePrincipal"
        Effect    = "Allow"
        Principal = {
          AWS = aws_cloudfront_origin_access_identity.oai.iam_arn
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.react_app.arn}/*"
      }
    ]
  })
}
