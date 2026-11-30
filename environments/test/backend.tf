terraform {
  backend "s3" {
    bucket       = "cloud5-tfstate-470451491459"
    key          = "test/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}