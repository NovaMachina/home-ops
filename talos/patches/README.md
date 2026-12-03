# Talos Patching

`scripts/talos-generate-config.sh` (`task talos:generate-config`) renders the machine configs with `talosctl gen config`, using these strategic merge patches.

<https://www.talos.dev/latest/talos-guides/configuration/patching/>

## Layout

- `global/`: patches applied to every node
- `controller/`: patches applied to controllers only
- `../nodes/<hostname>.yaml`: per-node type, installer image (without tag), hostname and network
- `../secrets.sops.yaml`: cluster secrets bundle
- `../talenv.yaml`: Talos and Kubernetes versions
