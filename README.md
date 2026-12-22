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

## Multi-node Proxmox

Proxmox hosts `proxmox1` and `proxmox2` form one cluster (`hummingbird`) that shares a single API endpoint and API token. `proxmox_target_node` is the default placement for every resource. A Kubernetes node in `locals.tf` can override it with a per-VM `proxmox_node` attribute:

```hcl
k8s-node-4 = { vmid = 124, proxmox_node = "proxmox2", clone_source = "ubuntu-cloud-p2" }
```

Nodes without the attribute stay on `proxmox_target_node`, so existing VMs are unaffected. VMIDs and IP addresses are cluster-wide and must be unique.

Current placement: `k8s-master` and `k8s-node-1` to `k8s-node-3` run on `proxmox1`; `k8s-node-4` to `k8s-node-6` (VMIDs 124-126) run on `proxmox2`.

Storage (`local-lvm`) is node-local, and Proxmox cannot clone a template that uses local storage to another node. Each node therefore needs its own copy of the cloud-init template, and VMs set a per-VM `clone_source` naming the template on their node (defaults to `cloud_init_vm_clone_source`). Template names resolve cluster-wide, so each node's copy needs a distinct name and VMID: `ubuntu-cloud` (VMID 9000) lives on `proxmox1` and `ubuntu-cloud-p2` (VMID 9001) on `proxmox2`.

## Services outside the cluster

Infisical (VMID 102) and the container registry (VMID 103) run in LXC containers, not in Kubernetes. See [`docs/lxc-services.md`](docs/lxc-services.md) for the layout, the cutover runbook and the risks.

## Using Terraform

```sh
terraform -chdir=environments/homelab init
terraform -chdir=environments/homelab plan
terraform -chdir=environments/homelab apply
```

Always review the plan before applying: it must not replace running resources.

## Destroying infrastructure

Destroy all resources managed by the homelab environment:

```sh
terraform -chdir=environments/homelab destroy
```

Destroy a specific resource by targeting its module instance. For example, to destroy only the external edge container:

```sh
terraform -chdir=environments/homelab destroy -target='module.lxc["external-edge"]'
```

To destroy a Kubernetes node, target its corresponding module instance:

```sh
terraform -chdir=environments/homelab destroy -target='module.cloud_init_vm["k8s-node-1"]'
```

Always review the destroy plan before confirming. Targeted operations are intended for exceptional maintenance or recovery work; run a normal `terraform plan` afterward to identify any remaining drift.

## State

The homelab uses an ignored local state file. Terraform state can contain sensitive provider-managed values even when variables are marked sensitive. Migrate to an encrypted remote backend with access controls and locking before adding collaborators or automated applies.