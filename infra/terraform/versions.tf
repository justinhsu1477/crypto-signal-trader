terraform {
  required_version = ">= 1.10"

  # state、token、plan 內容都留在 HCP Terraform，不會出現在公開 repo
  # organization 刻意不寫：由環境變數 TF_CLOUD_ORGANIZATION 提供
  cloud {
    workspaces {
      name = "crypto-signal-trader-prod"
    }
  }

  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

# token 由環境變數提供：DIGITALOCEAN_TOKEN、CLOUDFLARE_API_TOKEN
provider "digitalocean" {}
provider "cloudflare" {}
