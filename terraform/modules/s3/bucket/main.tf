resource "aws_s3_bucket" "this" {
  bucket = "${var.project}-${var.env}-${var.name}"
}
