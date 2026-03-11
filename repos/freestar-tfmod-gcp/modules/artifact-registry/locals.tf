locals {
  # Flatten per-repository iam_members into a single map keyed by "<repo_key>/<role>/<member>"
  iam_bindings = {
    for pair in flatten([
      for repo_key, repo in var.repositories : [
        for binding in repo.iam_members : {
          key      = "${repo_key}/${binding.role}/${binding.member}"
          repo_key = repo_key
          role     = binding.role
          member   = binding.member
        }
      ]
    ]) : pair.key => pair
  }
}
