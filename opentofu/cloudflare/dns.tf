resource "cloudflare_dns_record" "internal_wildcard" {
  zone_id = "1a618ed994e3bc2ea534512b17e4b63f"
  name    = "*.internal.otknoy.com"
  type    = "A"
  content = "100.125.102.40"
  ttl     = 1
  proxied = false
}
