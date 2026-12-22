variable "enable_inspection" {
  type    = bool
  default = false
}
variable "enable_hybrid_dns" {
  type    = bool
  default = false
}
output "hybrid_dns_inbound_ip" {
  value = module.network.resolver_ip
}
