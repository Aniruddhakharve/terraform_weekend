terraform {
  backend "s3" {
    bucket       = "terraweek-state-aniruddha-20261217-6f2a9c"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true

  }
}
