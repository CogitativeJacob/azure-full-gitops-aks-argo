locals {
  users = {
    test-user = {
      user_principal_name   = "test.user@${var.aad_domain}"
      display_name          = "Test User"
      password              = var.bootstrap_password
      force_password_change = false
    }
  }
}

resource "azuread_user" "users" {
  for_each = local.users

  user_principal_name   = each.value.user_principal_name
  display_name          = each.value.display_name
  password              = each.value.password
  force_password_change = each.value.force_password_change
}
