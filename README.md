# terraform-snippets

A collection of small, self-contained Terraform examples ("snippets") for common cloud infrastructure patterns. Each snippet lives in its own folder, has its own README, and can be applied on its own.

The goal is to have working, readable references you can copy into real projects, or use to learn how a pattern works end to end, instead of rebuilding them from scratch each time.

> [!WARNING]
> These snippets are for learning and testing. They are not production-ready modules: review the resources, permissions and defaults before applying any of them to a real environment.

## Snippets

| Snippet | Cloud | What it does |
| --- | --- | --- |
| [`wif-oidc-gcp`](wif-oidc-gcp/README.md) | Google Cloud | Lets GitHub Actions authenticate to GCP with OIDC and Workload Identity Federation, so pipelines need no service account keys. Includes a sample Flask app to deploy to Cloud Run from a workflow. |

## Why use it

- **Keyless CI/CD:** the `wif-oidc-gcp` snippet replaces long-lived JSON service account keys stored as GitHub secrets with short-lived tokens issued per workflow run. Nothing to rotate, nothing to leak.
- **Scoped access:** only the GitHub owner and repositories you list can obtain credentials, and only with the roles you grant.
- **Reusable patterns:** each folder is a complete, minimal example you can apply, inspect and tear down.

## Snippet layout

Each snippet follows the same structure:

```
<snippet>/
  README.md        # What it creates, prerequisites, usage, security notes
  iac/             # Terraform code (versions, variables, locals, main, outputs)
                   # plus *.example files to copy and fill in
  app/             # Optional sample application used to test the setup
```

## Getting started

Prerequisites (common to all snippets):

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- The CLI and credentials of the target cloud (for example `gcloud auth application-default login` for GCP)

Then pick a snippet and follow its README. In general:

```bash
cd <snippet>/iac
cp terraform.tfvars.example terraform.tfvars   # fill in your values
terraform init
terraform plan
terraform apply
```

To remove everything a snippet created:

```bash
terraform destroy
```

## Notes

- `*.tfvars`, `*.tfstate` and `.terraform/` are ignored by Git, since they can contain project IDs, secrets or state. Only the `*.example` files are committed.
- Grant the least privilege you need: example roles are intentionally broad so the demos work out of the box.
