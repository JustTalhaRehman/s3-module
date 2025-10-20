resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

# STEP 1: Ownership controls set karein. Public access ke liye yeh zaroori hai.
resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# STEP 2: Public access block ko configure karein. Yeh hamesha banega.
# Iski settings 'make_public' variable ke hisab se badlengi.
# Yeh STEP 1 par nirbhar (depend) karta hai.
resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = !var.make_public
  block_public_policy     = !var.make_public
  ignore_public_acls      = !var.make_public
  restrict_public_buckets = !var.make_public

  depends_on = [aws_s3_bucket_ownership_controls.this]
}

/*
# STEP 3: Public policy sirf tab lagayein jab bucket public ho.
# Yeh resource STEP 2 par nirbhar (depend) karta hai, taaki lock pehle hat jaye.
resource "aws_s3_bucket_policy" "public_read" {
  count  = var.make_public ? 1 : 0
  bucket = aws_s3_bucket.this.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = "*",
      Action    = "s3:GetObject",
      Resource  = "${aws_s3_bucket.this.arn}/*"
    }]
  })

  depends_on = [aws_s3_bucket_public_access_block.this]
}
*/