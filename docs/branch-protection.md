# Branch Protection (Thursday, Slide 05)

Talking point for class: no developer should be able to push code directly
to `main` without another human reviewing the Pull Request first.

To demo this live on a real GitHub repo:

1. Repo Settings -> Branches -> Add branch protection rule for `main`.
2. Enable "Require a pull request before merging".
3. Enable "Require approvals" (set to 1).
4. Enable "Require status checks to pass before merging" and select the
   `build-and-test` and `plan` checks from the workflows in this repo.
5. Try to push directly to `main` from the terminal — show the rejection.
6. Open a PR instead, let the `terraform plan` / `build-and-test` checks
   run, then merge — show `apply` / `deploy-green` firing automatically.
