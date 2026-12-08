# terraform

IaC for infrastructure that lives *outside* the Kubernetes cluster:

- **OPNsense** firewall — VLAN interfaces, filter rules, Unbound DNS and
  Dnsmasq hosts
- **Proxmox VE** — host bridges, Talos node VMs and their install media

Runs on **OpenTofu** (`tofu`), pinned via `mise`. Requires 1.12 or later.

## Layout

```
terraform/
  versions.tf              provider + version constraints, S3 backend
  providers.tf             provider config, decrypts secrets.sops.yaml
  variables.tf             endpoints / TLS toggles (non-secret)
  opnsense.tf              VLANs, filter rules, DNS and DHCP hosts
  proxmox-network.tf       Proxmox host bridges
  talos.tf                 Talos node inventory
  secrets.sops.yaml        SOPS-encrypted API credentials
  secrets.sops.yaml.example
  backend.tfbackend.example
  terraform.auto.tfvars.example
  modules/                 resource logic; the values live in the files above
    opnsense/              VLAN interfaces, filter rules, Unbound and Dnsmasq
    talos/                 Talos node VMs and install ISOs
    proxmox-network/       Proxmox host bridges
```

## Secrets

Credentials live in `secrets.sops.yaml`, encrypted with the same age key as the
rest of the repo (`.sops.yaml` has a `terraform/**` full-file rule). The
`carlpett/sops` provider decrypts it at plan/apply time using
`SOPS_AGE_KEY_FILE` (`./age.key`, exported by mise).

First-time setup:

```sh
cp secrets.sops.yaml.example secrets.sops.yaml
$EDITOR secrets.sops.yaml          # fill in real values
sops --encrypt --in-place secrets.sops.yaml
```

Later edits: `task terraform:edit-secrets`.

### OPNsense API key
System → Access → Users → (a dedicated `terraform` user) → API keys.

### Proxmox API token
Datacenter → Permissions → API Tokens. Create `terraform@pve!terraform`,
grant it a role with the privileges the bpg/proxmox provider needs
(`PVEVMAdmin` + datastore/SDN as required). Token string form:
`USER@REALM!TOKENID=UUID`.

## Settings

The defaults in `variables.tf` are placeholders. Copy
`terraform.auto.tfvars.example` to `terraform.auto.tfvars` (gitignored) and set
the real values before running a plan.

## Usage

```sh
task terraform:init
task terraform:plan
task terraform:apply
task terraform:fmt
task terraform:validate
```

Or call `tofu` directly from this directory.

## Notes

- State is in an S3 backend (Garage). Copy `backend.tfbackend.example` to
  `backend.tfbackend` (gitignored) and fill in the credentials;
  `task terraform:init` passes it to `tofu init`.
- Take an OPNsense config backup / snapshot before the first `apply`.
- Providers: [`browningluke/opnsense`](https://registry.terraform.io/providers/browningluke/opnsense/latest/docs),
  [`bpg/proxmox`](https://registry.terraform.io/providers/bpg/proxmox/latest/docs).
