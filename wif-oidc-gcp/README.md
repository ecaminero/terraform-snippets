# WIF (Workload Identity Federation): GCP + GitHub Actions

Terraform configuration that lets GitHub Actions workflows authenticate to Google Cloud using OIDC and Workload Identity Federation, so no service account keys are needed.

> [!WARNING]
> This is a test repository and is not production-ready. Applying it creates IAM resources that allow external GitHub repositories to obtain credentials in your GCP project. Do not use it unless you understand the implications.

## What it creates

- A **Workload Identity Pool** (`github-actions-pool`).
- A **GitHub OIDC provider** (`github-provider`) in that pool, trusting `https://token.actions.githubusercontent.com` and only accepting tokens from the allowed owner and repositories.
- A **service account** (`wif-github-actions-sa`) that the workflows impersonate.
- A `roles/iam.workloadIdentityUser` binding on the service account for each allowed repository.
- The project-level roles granted to the service account (see [Roles](#roles)).
- Optionally, the required APIs (`iam`, `iamcredentials`, `sts`).

## Prerequisites

- Terraform >= 1.5
- The `gcloud` CLI, authenticated with an account that has IAM admin permissions on the project:

  ```bash
  gcloud auth application-default login
  ```

- The required APIs enabled. Terraform enables `iam`, `iamcredentials` and `sts` when `enable_apis = true` (the default), but `cloudresourcemanager` must already be enabled for Terraform to manage project IAM. To enable all of them by hand:

  ```bash
  gcloud services enable \
    iam.googleapis.com \
    iamcredentials.googleapis.com \
    sts.googleapis.com \
    cloudresourcemanager.googleapis.com
  ```

## Repository layout

```
iac/
  versions.tf                 # Terraform and Google provider versions
  variables.tf                # Input variables
  locals.tf                   # Pool/provider/SA IDs, project roles, attribute condition
  main.tf                     # APIs, pool, OIDC provider, service account, IAM bindings
  outputs.tf                  # Values to use in the workflow
  repositories.yaml.example   # Allowed owner and repositories (copy to repositories.yaml)
  terraform.tfvars.example    # Example variable values (copy to terraform.tfvars)
app/
  app.py                      # Sample Flask app to deploy from a workflow
  Containerfile               # Container image (gunicorn, Cloud Run compatible)
  requirements.txt
```

## Usage

```bash
cd iac
cp terraform.tfvars.example terraform.tfvars      # set your project_id
cp repositories.yaml.example repositories.yaml    # set your owner and repositories
terraform init
terraform plan
terraform apply
```

The allowed repositories are defined in `repositories.yaml`:

```yaml
github_owner: my-org
repositories:
  - my-org/my-repo
  - my-org/another-repo
```

### Variables

| Name                | Description                                                                 | Default             |
| ------------------- | --------------------------------------------------------------------------- | ------------------- |
| `project_id`        | GCP project ID where Workload Identity Federation is created.               | `""`                |
| `region`            | Default region for the Google provider.                                     | `us-central1`       |
| `repositories_file` | Path to the YAML file with `github_owner` and `repositories` (`owner/repo`). | `repositories.yaml` |
| `enable_apis`       | Enable the required APIs in the project.                                    | `true`              |

### Roles

The roles granted to the service account are defined in `project_roles` in `iac/locals.tf`:

- `roles/artifactregistry.writer`
- `roles/run.developer`
- `roles/run.admin`
- `roles/cloudbuild.builds.editor`
- `roles/iam.serviceAccountUser`
- `roles/storage.admin`
- `roles/logging.viewer`

Edit that list to grant only what your pipeline needs.

### Outputs

| Name                          | Description                                                          |
| ----------------------------- | -------------------------------------------------------------------- |
| `workload_identity_provider`  | Value for `workload_identity_provider` in `google-github-actions/auth`. |
| `service_account_email`       | Value for `service_account` in `google-github-actions/auth`.         |
| `workload_identity_pool_name` | Full resource name of the Workload Identity Pool.                    |

## Configuring the workflow

After `terraform apply`, read the outputs:

```bash
terraform output workload_identity_provider
terraform output service_account_email
```

Then use them in your workflow:

```yaml
permissions:
  contents: read
  id-token: write   # required for OIDC

steps:
  - uses: actions/checkout@v4

  - uses: google-github-actions/auth@v2
    with:
      workload_identity_provider: <workload_identity_provider output>
      service_account: <service_account_email output>
```

## Security

- The OIDC provider has an **attribute condition** that only accepts tokens whose `repository_owner` is `github_owner` and whose `repository` is listed in `repositories.yaml`. Without it, any GitHub repository could try to authenticate.
- The `roles/iam.workloadIdentityUser` binding is created per repository using `attribute.repository`, so only those repositories can impersonate the service account.
- The default roles are broad (for example `roles/run.admin` and `roles/storage.admin`). Reduce `project_roles` to the **least privilege** your pipeline needs.
