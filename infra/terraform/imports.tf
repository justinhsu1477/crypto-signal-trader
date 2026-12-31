# 接管現有資源；第一次 apply 成功後可以刪掉這個檔案
import {
  to = digitalocean_droplet.app
  id = var.droplet_id
}

import {
  for_each = var.dns_record_ids
  to       = cloudflare_dns_record.app[each.key]
  id       = "${var.cloudflare_zone_id}/${each.value}"
}
