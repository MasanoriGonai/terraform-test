resource "aws_dynamodb_table" "terraform_state_lock" {
  name           = "dynamodb_sample" # 任意の名前を記述する
  write_capacity = 1
  read_capacity  = 1
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S" #　String型の[S]
  }
}