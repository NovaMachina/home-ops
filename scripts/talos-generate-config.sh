#!/usr/bin/env bash
# Render per-node Talos machine configs into talos/clusterconfig/.
#
# Inputs: talos/talenv.yaml (versions), talos/secrets.sops.yaml (secrets bundle),
# talos/patches/{global,controller}/*.yaml and talos/nodes/<hostname>.yaml.
set -Eeuo pipefail

readonly CLUSTER_NAME="kubernetes"
readonly ENDPOINT="https://10.0.40.10:6443"

TALOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../talos" && pwd)"
readonly TALOS_DIR
readonly OUT_DIR="${1:-${TALOS_DIR}/clusterconfig}"

# Generated files and the intermediates below contain cluster secrets
umask 077
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

talos_version="$(yq --exit-status '.talosVersion' "${TALOS_DIR}/talenv.yaml")"
kubernetes_version="$(yq --exit-status '.kubernetesVersion' "${TALOS_DIR}/talenv.yaml")"

sops --decrypt "${TALOS_DIR}/secrets.sops.yaml" >"${work}/secrets.yaml"

patches=()
for patch in "${TALOS_DIR}"/patches/global/*.yaml; do
    patches+=(--config-patch "@${patch}")
done
for patch in "${TALOS_DIR}"/patches/controller/*.yaml; do
    patches+=(--config-patch-control-plane "@${patch}")
done

talosctl gen config "${CLUSTER_NAME}" "${ENDPOINT}" \
    --with-secrets "${work}/secrets.yaml" \
    --talos-version "${talos_version}" \
    --kubernetes-version "${kubernetes_version}" \
    --with-docs=false \
    --with-examples=false \
    --output "${work}" \
    "${patches[@]}"

mkdir -p "${OUT_DIR}"
endpoints=()
nodes=()
for node_file in "${TALOS_DIR}"/nodes/*.yaml; do
    hostname="$(basename "${node_file}" .yaml)"
    type="$(yq --exit-status 'select(.machine) | .machine.type' "${node_file}")"
    address="$(yq --exit-status 'select(.kind == "LinkConfig") | .addresses[0].address' "${node_file}")"
    ip="${address%/*}"

    # Pin the installer image of this node to the Talos version in talenv.yaml
    TAG="${talos_version}" yq '(select(.machine) | .machine.install.image) += ":" + strenv(TAG)' \
        "${node_file}" >"${work}/node.yaml"

    case "${type}" in
        controlplane) base="${work}/controlplane.yaml"; endpoints+=("${ip}") ;;
        worker) base="${work}/worker.yaml" ;;
        *) echo "unknown machine type '${type}' in ${node_file}" >&2; exit 1 ;;
    esac
    nodes+=("${ip}")

    output="${OUT_DIR}/${CLUSTER_NAME}-${hostname}.yaml"
    talosctl machineconfig patch "${base}" --patch "@${work}/node.yaml" --output "${output}"
    talosctl validate --config "${output}" --mode cloud
done

cp "${work}/talosconfig" "${OUT_DIR}/talosconfig"
talosctl --talosconfig "${OUT_DIR}/talosconfig" config endpoint "${endpoints[@]}"
talosctl --talosconfig "${OUT_DIR}/talosconfig" config node "${nodes[@]}"
