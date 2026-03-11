locals {
  # Flatten service_account_emails x github_repositories into a map keyed by "<email>/<repo>"
  sa_repo_bindings = {
    for pair in flatten([
      for sa_email in var.service_account_emails : [
        for repo in var.github_repositories : {
          key                   = "${sa_email}/${repo}"
          service_account_email = sa_email
          repository            = repo
        }
      ]
    ]) : pair.key => pair
  }
}
