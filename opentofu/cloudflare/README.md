# Cloudflare

手動管理している固定 DNS レコードを OpenTofu で管理します。Talos とは独立した state を使用します。

Cloudflare Kubernetes Gateway が管理する Tunnel・DNS、cert-manager が更新する TXT レコード、DDNS が更新するレコードは各コントローラーで管理します。

## 初期設定

対象ゾーンに限定した DNS Read 権限の API トークンを環境変数 `CLOUDFLARE_API_TOKEN` に設定します。

```sh
tofu init
```

## 既存 DNS の取り込み

初回は手動管理の `*.internal.otknoy.com` を対象にします。
Cloudflare の DNS API で Zone ID、Record ID、タイプ、参照先、TTL、Proxy の状態、コメントやタグなどを確認し、`dns.tf` に `cloudflare_dns_record.internal_wildcard` として現行値を記述します。TTL が Auto の場合は `1` を指定します。

```sh
tofu import cloudflare_dns_record.internal_wildcard '<zone_id>/<record_id>'
tofu fmt -check
tofu validate
tofu plan -detailed-exitcode
```

plan の終了コードが 0（差分なし）になるまで現行値と定義を照合します。初回の取り込みに apply は不要です。

## 変更方法

1. HCL を変更し、読み取り専用トークンで plan を確認する。
2. PR で変更内容と plan をレビューする。
3. マージ後、管理端末で最新の定義を取得し、対象ゾーンの DNS Write 権限を持つトークンで plan を再確認して適用する。

state は管理端末で保管し、アクセスを制限したバックアップを取得します。state、保存した plan、API トークンは Git に登録しません。複数端末から運用する場合は、事前に共有 state とロックの仕組みを整備します。
