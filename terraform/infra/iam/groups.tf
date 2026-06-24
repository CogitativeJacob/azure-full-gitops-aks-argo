locals {
  groups = {
    aks_admins  = { display_name = "aks-dev-admins" }
    aks_writers = { display_name = "aks-dev-writers" }
    aks_readers = { display_name = "aks-dev-readers" }
  }

  group_members = {
    aks_admins  = []
    aks_writers = ["test-user"]
    aks_readers = []
  }
}

resource "azuread_group" "groups" {
  for_each = local.groups

  display_name     = each.value.display_name
  security_enabled = true
}

locals {
  membership_pairs = flatten([
    for group_key, members in local.group_members : [
      for user_key in members : {
        group_key = group_key
        user_key  = user_key
      }
    ]
  ])

  membership_map = {
    for pair in local.membership_pairs :
    "${pair.group_key}:${pair.user_key}" => pair
  }
}

resource "azuread_group_member" "memberships" {
  for_each = local.membership_map

  group_object_id  = azuread_group.groups[each.value.group_key].object_id
  member_object_id = azuread_user.users[each.value.user_key].object_id
}
