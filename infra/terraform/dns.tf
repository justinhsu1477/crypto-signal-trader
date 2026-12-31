locals {
  # proxied 必須和 Cloudflare 後台的現況一致
  dns_records = {
    root = { name = "hook-fi.com", proxied = true }
    www  = { name = "www.hook-fi.com", proxied = true }
    grpc = { name = "grpc.hook-fi.com", proxied = false }
  }
}

resource "cloudflare_dns_record" "app" {
  for_each = local.dns_records

  zone_id = var.cloudflare_zone_id
  name    = each.value.name
  type    = "A"
  content = digitalocean_droplet.app.ipv4_address
  proxied = each.value.proxied
  ttl     = 1 # 1 = 自動
}
