# Infisical and registry on Proxmox LXC

Infisical and the container registry run in their own LXC containers instead of the
Kubernetes cluster.

| Service   | VMID | Hostname                | LXC sizing           | Listens on (LAN)  | Public name                |
| --------- | ---- | ----------------------- | -------------------- | ----------------- | -------------------------- |
| infisical | 105  | `infisical`             | 2 cores, 4 GiB, 16 G | `<ip>:8080` HTTP  | `infisical.<lan_domain>`   |
| registry  | 106  | `registry`              | 1 core, 1 GiB, 40 G  | `<ip>:5000` HTTP  | `registry.<lan_domain>`    |

VMIDs 102-104 are skipped on purpose: retired containers (the old registry was 104) may still
exist, stopped, on the host. Check `pct list` and pick other IDs if 105/106 are taken.

## Docker feature flags

Proxmox only lets `root@pam` set LXC feature flags other than `nesting`, and Terraform uses an API token, so
Terraform creates both containers with `nesting=1` only. If Docker fails to start containers, run on the
Proxmox host as root: `pct set 105 --features nesting=1,keyctl=1` (and `106`), then restart the container.
`features` is in `ignore_changes` so this does not show up as drift.

## Layout

| Concern             | Where                                                                                       |
| ------------------- | ------------------------------------------------------------------------------------------- |
| LXC definitions     | `infrastructure/environments/homelab/locals.tf` (Docker needs `nesting` + `keyctl`)          |
| Services            | `configuration/playbooks/{infisical,registry}.yml`, Compose templates in `configuration/templates/` |
| TLS + proxying      | `edge/internal/Caddyfile`: explicit `infisical.` and `registry.` blocks, Cloudflare DNS-01   |
| Backups             | `configuration/playbooks/proxmox-backups.yml` (vzdump) plus a nightly `pg_dump` on the Infisical LXC |
| Domain              | `lan_domain` in `configuration/.env` (LXC hosts), `LAN_DOMAIN` in Infisical `/edge/internal` (Caddy), `DOMAIN` in the platform `cluster-vars` (cluster). Same value in all three |
| Secrets for the LXCs| Local `.env` / Ansible Vault, never Infisical (it has to start first)                        |

```text
clients -> https://infisical.<domain> / registry.<domain> -> internal-edge Caddy (LE cert) -> http://<lxc-ip>
```

## What changes for consumers

Hostnames stay `registry.<domain>` and `infisical.<domain>`, so image names and chart URLs do not change.

- **Registry now requires credentials.** Every push and pull authenticates (htpasswd users from `registry_users`).
  Consumers that need updating before auth is switched on:
  - CI workflows (`application-*`, `etl-ynab`, `platform` publish-charts): `docker login` and `helm registry login`
    with a `ci` user, fetched from Infisical like the edge pipeline does (no credentials in GitHub).
  - Cluster pulls: an image pull secret in each namespace that runs registry images (`applications`, `jobs`,
    app namespaces). Sync a `kubernetes.io/dockerconfigjson` Secret from Infisical, add `imagePullSecrets` to the
    `nextjs` chart, and to the Airflow `KubernetesPodOperator` pods (`airflow-dags/common/k8s.py`).
  - Flux pulling the OCI charts is unaffected (charts are built from git).
  Set `registry_auth_enabled: false` in `configuration/vars/services.yml` for the cutover and flip it to `true`
  (re-run `registry.yml`) once every consumer has credentials.
- **Infisical is reached over HTTPS at its hostname** instead of the in-cluster Service. Places that hard-code
  the Service address (`infisical-infisical-standalone-infisical.platform-services.svc.cluster.local:8080`):
  `platform/platform-services/infisical/bootstrap/infisical-auth.yaml`,
  `platform/platform/controllers/arc/arc-runners-scale-set-release.yaml` (`INFISICAL_URL`),
  `etl-ynab/etl_ynab/config.py` (`DEFAULT_INFISICAL_URL`) and the `platform-services` network policy
  (`infisical/network-policy.yaml`, no longer needed).
  The edge deploy pipeline reads Infisical to deploy the Caddy that fronts Infisical. To avoid that loop,
  point the ARC runner's `INFISICAL_URL` straight at `http://<infisical-ip>:8080` rather than at the hostname.
- **Kubernetes Auth in Infisical** must reach the API server from the LXC: in the machine identity set the
  Kubernetes host to `https://<k8s-master-ip>:6443`, add the cluster CA and a token-reviewer JWT (the
  `infisical-secrets` ServiceAccount already has `system:auth-delegator`). The identity IDs stay the same
  because the database moves with its data.

## Cutover runbook (needs Derek's go-ahead; nothing here has been run)

1. **Provision.** Set `infisical` and `registry` in `lxc_ip_addresses` in the local `terraform.tfvars` (the
   existing `insifical1` key is a typo and is ignored), `terraform plan` and confirm it only *adds* two
   containers, then `apply`. Set up `.env` (`lan_domain`, secrets, `registry_users`,
   `proxmox_backup_storage`) and `hosts.ini` (`[infisical]`, `[registry]`, `[proxmox]`).
2. **Configure.** `ansible-playbook playbooks/infisical.yml` and `registry.yml` (with `registry_auth_enabled:
   false`), `node-exporter.yml --limit infisical:registry`, and `proxmox-backups.yml`. Copy
   `ENCRYPTION_KEY` and `AUTH_SECRET` from the in-cluster `infisical-secrets` Secret into `.env` first: a
   different key cannot decrypt the migrated data. Store `ENCRYPTION_KEY` offline.
3. **Stage Infisical values** (in the *current* Infisical, so they migrate with the dump): add `LAN_DOMAIN`,
   `INFISICAL_UPSTREAM` and `REGISTRY_UPSTREAM` to `/edge/internal`.
4. **Migrate Infisical data** (brief read-only window; secrets written meanwhile are lost):
   ```sh
   kubectl -n platform-services exec infisical-postgres-0 -- pg_dump -U postgres -Fc <db> > infisical.dump
   # on the LXC, in /opt/infisical
   docker compose exec -T db pg_restore -U infisical -d infisical --clean --if-exists --no-owner < infisical.dump
   docker compose restart infisical
   ```
   Check the user, DB and Postgres major version first (`kubectl ... psql -c 'SHOW server_version'`): the LXC
   image must be the same major or newer (`infisical_postgres_image`). Redis holds no data to carry over.
   Verify at `http://<infisical-ip>:8080` (log in, open a secret) before going on.
5. **Migrate registry data:** `rsync -a` `/opt/registry/data/` from `k8s-node-2` to `/opt/registry/data/` on the
   registry LXC (same on-disk layout), then `curl http://<registry-ip>:5000/v2/_catalog` should list the images.
6. **Edge cutover.** Merge the `edge` PR; its deploy sends `infisical.` and `registry.` to the LXCs.
   Confirm both URLs over HTTPS.
7. **Platform PR.** Point the consumers listed above at the new Infisical address; remove the Infisical server
   (HelmRelease, PVCs, StorageClass, network policy) and the registry (HelmRelease, chart, PVC) from
   `platform-services`, keeping the secrets operator and the `bootstrap` identity objects. Leave the PVs
   (`Retain`) and the `/opt/infisical`, `/opt/registry` host data in place as the rollback copy for a couple of
   weeks. Flux must not be allowed to prune the PVs.
8. **Registry auth.** Roll out credentials to CI and the cluster, then set `registry_auth_enabled: true` and
   re-run `registry.yml`.
9. **Restore test.** Restore the first vzdump of each LXC to a spare VMID and confirm Infisical starts and
   decrypts a secret.

**Rollback** before step 7: point the edge `INFISICAL_UPSTREAM`/`REGISTRY_UPSTREAM` back, or revert the edge
PR, since the in-cluster services are still running. After step 7, redeploy them from git (PV data is intact).

## Risks to accept or mitigate

- **Single point of failure.** Both services now depend on one Proxmox node (`proxmox1`): if it goes down,
  secrets sync and image pulls stop. Existing pods keep running, but a rescheduled pod cannot pull its image
  and the operator cannot refresh secrets. Placing the registry on `proxmox2` would split them (the LXC
  module call needs a per-container `proxmox_node`, as the k8s VMs have).
- **Edge dependency.** Both are reached through `internal-edge`; if Caddy is down, so are they. Use the direct
  `http://<ip>` addresses for break-glass access (and for the runner, above).
- **Secrets bootstrap.** The LXC secrets live in `.env`/Vault, not Infisical. Losing `ENCRYPTION_KEY` loses the
  data. Keep the key and the `.env` in a password manager.
- **Backups on the same host** do not survive losing it. Use separate storage and an off-site copy.
