output "acr_login_server" {
  value = module.acr_module.acr_login_server
  depends_on = [module.acr_module]
}
