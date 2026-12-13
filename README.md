# Hummingbird Labs Infrastructure

Terraform source for Hummingbird Labs Proxmox infrastructure.

## Layout

```text
modules/
  proxmox-cloud-init-vm/  # Reusable cloud-init VM
  proxmox-lxc/            # Reusable LXC container
environments/
  homelab/                # Homelab-specific desired state
```

`environments/homelab` is the Terraform root module. It composes reusable modules while keeping provider credentials and environment-specific inputs local.

## Local setup

Terraform credentials and state remain local and are ignored by Git:

```sh
cp environments/homelab/terraform.tfvars.example environments/homelab/terraform.tfvars
```

Set the local values without committing `terraform.tfvars`, state files, private keys, tokens, or passwords.

## Using Terraform

```sh
terraform -chdir=environments/homelab init
terraform -chdir=environments/homelab plan
terraform -chdir=environments/homelab apply
```

The module refactor uses `moved` blocks to preserve existing resource identities. Review the plan: it should show moves, not replacement of running resources.

## Destroying infrastructure

Destroy all resources managed by the homelab environment:

```sh
terraform -chdir=environments/homelab destroy
```

Destroy a specific resource by targeting its module instance. For example, to destroy only the Home Assistant Edge container:

```sh
terraform -chdir=environments/homelab destroy -target='module.lxc["home-assistant-edge"]'
```

To destroy a Kubernetes node, target its corresponding module instance:

```sh
terraform -chdir=environments/homelab destroy -target='module.cloud_init_vm["k8s-node-1"]'
```

Always review the destroy plan before confirming. Targeted operations are intended for exceptional maintenance or recovery work; run a normal `terraform plan` afterward to identify any remaining drift.

## State

The homelab uses an ignored local state file. Terraform state can contain sensitive provider-managed values even when variables are marked sensitive. Migrate to an encrypted remote backend with access controls and locking before adding collaborators or automated applies.