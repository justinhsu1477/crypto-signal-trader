# Terraform：主機與 DNS

用 Terraform 接管**已經存在**的資源，不會新建任何東西。plan 和 apply 都在 HCP Terraform 跑，GitHub Actions 只檢查格式和語法。

| 管理 | 不管理 |
|------|--------|
| DigitalOcean 主機 1 台 | Neon 資料庫 |
| Cloudflare DNS A 紀錄 3 筆（`dns.tf`） | 主機裡面的東西（Docker、`.env.prod`、憑證） |
| | 程式部署（仍由 `cd.yml` 負責） |
| | DigitalOcean、Cloudflare 的其他設定 |

## 第一次設定（要自己做）

1. **HCP Terraform**：建立 organization 和 workspace `crypto-signal-trader-prod`，連到這個 repo，working directory 填 `infra/terraform`，確認 auto-apply 是關的。
2. **環境變數**（設成 Sensitive，第一次只給讀取權限）
   - `DIGITALOCEAN_TOKEN`：Droplet 讀取
   - `CLOUDFLARE_API_TOKEN`：只限這個網域，DNS 讀取
3. **Terraform variables**
   - `droplet_id`：主機頁面網址 `/droplets/` 後面的數字
   - `cloudflare_zone_id`：Cloudflare 網域的 Overview 頁
   - `dns_record_ids`：型別選 HCL，格式 `{ root = "...", www = "...", grpc = "..." }`，ID 用下面的指令查

   ```bash
   curl -s -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
     "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records" \
     | jq -r '.result[] | [.name, .type, .proxied, .id] | @tsv'
   ```
4. **`droplet.tf`**：把 4 個 `TODO_` 換成後台的現況，沒換完 plan 會直接失敗。`image` 和 `size` 填錯時 plan 不會提醒，要自己核對。
5. **`dns.tf`**：核對 `proxied` 和紀錄類型。如果 `www` 是 CNAME，要另外寫一個資源。

`versions.tf` 沒有寫 organization。要在本機連 HCP Terraform 時，先設環境變數：

```bash
export TF_CLOUD_ORGANIZATION=<你的 organization>
terraform login
terraform init
```

## 哪種 plan 可以按確認

**`4 to import, 0 to add, 0 to change, 0 to destroy`**

| 看到什麼 | 怎麼辦 |
|----------|--------|
| `must be replaced`，或 `prevent_destroy` 錯誤 | **會重建主機，停下來，不要 merge 也不要確認** |
| `to destroy` 不是 0 | 停下來 |
| `to add` 不是 0 | 有紀錄沒對到 ID，補 `dns_record_ids` |
| `to change` 不是 0 | 改 `.tf` 去符合現況，不要讓 Terraform 去改後台 |

唯一的例外：`1 to change`，而且內容**只有** `+ graceful_shutdown = false`。這個欄位只存在 Terraform 的 state，provider 匯入時不會填，確認後不會動到主機。

apply 成功後可以刪掉 `imports.tf`。

## 本機檢查

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```
