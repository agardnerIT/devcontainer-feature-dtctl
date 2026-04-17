#!/bin/sh
set -e

echo "Activating feature 'dtctl'"

REQUESTED_VERSION="${VERSION:-latest}"
REPO_OWNER="dynatrace-oss"
REPO_NAME="dtctl"

case "$(uname -s)" in
    Linux)  os="linux" ;;
    *)
        echo "Unsupported OS: $(uname -s). This feature currently supports Linux containers only."
        exit 1
        ;;
esac

case "$(uname -m)" in
    x86_64|amd64) arch="amd64" ;;
    aarch64|arm64) arch="arm64" ;;
    *)
        echo "Unsupported architecture: $(uname -m)"
        exit 1
        ;;
esac

apt_get_update_if_needed() {
    if [ ! -d /var/lib/apt/lists ] || [ -z "$(ls -A /var/lib/apt/lists 2>/dev/null)" ]; then
        apt-get update
    fi
}

if ! command -v curl >/dev/null 2>&1 || ! command -v tar >/dev/null 2>&1; then
    apt_get_update_if_needed
    DEBIAN_FRONTEND=noninteractive apt-get -y install --no-install-recommends curl ca-certificates tar
fi

if [ "${REQUESTED_VERSION}" = "latest" ] || [ -z "${REQUESTED_VERSION}" ]; then
    echo "Resolving latest dtctl release..."
    latest_tag="$(curl -fsSL "https://api.github.com/repos/${REPO_OWNER}/${REPO_NAME}/releases/latest" | sed -n 's/.*"tag_name": "\([^"]*\)".*/\1/p' | head -n 1)"
    if [ -z "${latest_tag}" ]; then
        echo "Failed to resolve latest release tag for ${REPO_OWNER}/${REPO_NAME}."
        exit 1
    fi
    tag="${latest_tag}"
else
    case "${REQUESTED_VERSION}" in
        v*) tag="${REQUESTED_VERSION}" ;;
        *) tag="v${REQUESTED_VERSION}" ;;
    esac
fi

version_no_v="${tag#v}"
asset="dtctl_${version_no_v}_${os}_${arch}.tar.gz"
url="https://github.com/${REPO_OWNER}/${REPO_NAME}/releases/download/${tag}/${asset}"

echo "Installing dtctl ${tag} (${os}/${arch})"

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

curl -fsSL "${url}" -o "${tmpdir}/${asset}"
tar -xzf "${tmpdir}/${asset}" -C "${tmpdir}"

install -m 0755 "${tmpdir}/dtctl" /usr/local/bin/dtctl

echo "Installed dtctl: $(dtctl version || true)"