locals {
  # Flatten each service account's roles list into a map keyed by "<sa_key>/<role>"
  role_bindings = {
    for pair in flatten([
      for sa_key, sa in var.service_accounts : [
        for role in sa.roles : {
          key    = "${sa_key}/${role}"
          sa_key = sa_key
          role   = role
        }
      ]
    ]) : pair.key => pair
  }

  # Flatten custom roles -> service account bindings into a map keyed by "<role_key>/<sa_key>"
  custom_role_bindings = {
    for pair in flatten([
      for role_key, role in var.custom_roles : [
        for sa_key in role.service_account_keys : {
          key      = "${role_key}/${sa_key}"
          role_key = role_key
          sa_key   = sa_key
        }
      ]
    ]) : pair.key => pair
  }
}
