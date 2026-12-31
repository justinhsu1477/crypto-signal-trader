variable "droplet_id" {
  description = "現有主機的 ID"
  type        = string
}

variable "cloudflare_zone_id" {
  description = "hook-fi.com 的 Zone ID"
  type        = string
}

variable "dns_record_ids" {
  description = "現有 DNS 紀錄的 ID，key 要和 dns.tf 相同（root / www / grpc）"
  type        = map(string)
}
