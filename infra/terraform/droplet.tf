# ⚠️ TODO：以下 4 個值必須換成 DigitalOcean 後台的現況（不是想要的值）才能 merge
# image 和 size 在 ignore_changes 裡，填錯時 plan 不會提醒，要自己核對
locals {
  droplet = {
    name   = "TODO_DROPLET_NAME"
    region = "TODO_REGION"
    size   = "TODO_SIZE"
    image  = "TODO_IMAGE"
  }
}

resource "digitalocean_droplet" "app" {
  name   = local.droplet.name
  region = local.droplet.region
  size   = local.droplet.size
  image  = local.droplet.image

  # 後台若有開 backups、ipv6、monitoring 或設 tags，也要照現況寫在這裡，
  # 否則 plan 會想關掉它們；ipv6 和 monitoring 會變成重建主機

  lifecycle {
    prevent_destroy = true
    # image、ssh_keys、user_data 一改就會重建主機
    # size 一改，provider 會調整規格後自動開機
    # graceful_shutdown：provider 匯入時不會填這個欄位，忽略它，plan 才不會多出這一行
    ignore_changes = [image, size, ssh_keys, user_data, graceful_shutdown]

    # 還有 TODO 沒填就讓 plan 直接失敗
    precondition {
      condition     = !anytrue([for v in values(local.droplet) : startswith(v, "TODO")])
      error_message = "droplet.tf 還有 TODO 沒換成後台的現況。"
    }
  }
}
