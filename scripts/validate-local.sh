#!/usr/bin/env bash

#==============================================================================
# LOCAL VALIDATION SCRIPT
#==============================================================================

set -euo pipefail

#==============================================================================
# PATH SETUP
#==============================================================================

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tools_dir="${repo_root}/.tools"
artifacts_dir="${repo_root}/.artifacts"
image_name="devsecops-supply-chain-lab-app:test"

#==============================================================================
# TOOL PATHS
#==============================================================================

syft_bin="${tools_dir}/syft"
grype_bin="${tools_dir}/grype"
gitleaks_bin="${tools_dir}/gitleaks"
hadolint_bin="${tools_dir}/hadolint"
conftest_bin="${tools_dir}/conftest"
actionlint_bin="${tools_dir}/actionlint"

#==============================================================================
# CHECKSUM HELPER
#==============================================================================

calculate_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

#==============================================================================
# DOWNLOAD HELPER
#==============================================================================

download_and_verify() {
  local url="$1"
  local checksum="$2"
  local output="$3"

  curl -fsSL "$url" -o "$output"
  actual_checksum="$(calculate_sha256 "$output")"

  if [ "$actual_checksum" != "$checksum" ]; then
    echo "checksum verification failed for ${output}"
    exit 1
  fi
}

#==============================================================================
# PLATFORM DETECTION
#==============================================================================

mkdir -p "$tools_dir" "$artifacts_dir"
system_name="$(uname -s)"
machine_name="$(uname -m)"

if [ "$system_name" = "Darwin" ] && [ "$machine_name" = "arm64" ]; then
  syft_archive="syft_1.45.1_darwin_arm64.tar.gz"
  syft_checksum="2f79ccbba6236636125d1ece60a6dc71d4e4f91b9f580cc2afbbafc763ff353d"
  grype_archive="grype_0.114.0_darwin_arm64.tar.gz"
  grype_checksum="c750fc57d0558d08428efb6072f76c8ad259f4029366544605e5285f80158a03"
  gitleaks_archive="gitleaks_8.30.1_darwin_arm64.tar.gz"
  gitleaks_checksum="b40ab0ae55c505963e365f271a8d3846efbc170aa17f2607f13df610a9aeb6a5"
  hadolint_asset="hadolint-macos-arm64"
  hadolint_checksum="3625e2e9f43dcfe7bd38738a5f5520ed50ce39ed28485266e6803dd7bc197b10"
  conftest_archive="conftest_0.68.2_Darwin_arm64.tar.gz"
  conftest_checksum="cdb5445179e0cc42906e2b0233694900f272a501878d416a9c875b1f7bdfd34c"
  actionlint_archive="actionlint_1.7.12_darwin_arm64.tar.gz"
  actionlint_checksum="aba9ced2dee8d27fecca3dc7feb1a7f9a52caefa1eb46f3271ea66b6e0e6953f"
elif [ "$system_name" = "Linux" ] && [ "$machine_name" = "x86_64" ]; then
  syft_archive="syft_1.45.1_linux_amd64.tar.gz"
  syft_checksum="20c84195e24927f50a3b2269946be51f4c4abc9d2f145fee7388b4199149f716"
  grype_archive="grype_0.114.0_linux_amd64.tar.gz"
  grype_checksum="edda0968d8827daab01d32b3cd7de192ae0915005e7bbfcfef9e68e79bc43343"
  gitleaks_archive="gitleaks_8.30.1_linux_x64.tar.gz"
  gitleaks_checksum="551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb"
  hadolint_asset="hadolint-linux-x86_64"
  hadolint_checksum="6bf226944684f56c84dd014e8b979d27425c0148f61b3bd99bcc6f39e9dc5a47"
  conftest_archive="conftest_0.68.2_Linux_x86_64.tar.gz"
  conftest_checksum="e8144c6d6d2ae0260b869caa60c7c262a1f95ac63ec1e5d2fb19be452d606347"
  actionlint_archive="actionlint_1.7.12_linux_amd64.tar.gz"
  actionlint_checksum="8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8"
else
  echo "unsupported validation platform ${system_name}/${machine_name}"
  exit 1
fi

#==============================================================================
# ARCHIVE INSTALL HELPER
#==============================================================================

install_archive_tool() {
  local binary_name="$1"
  local archive_name="$2"
  local checksum="$3"
  local url="$4"
  local binary_path="${tools_dir}/${binary_name}"

  if [ -x "$binary_path" ]; then
    return
  fi

  local archive_path="${tools_dir}/${archive_name}"
  download_and_verify "$url" "$checksum" "$archive_path"
  tar -xzf "$archive_path" -C "$tools_dir" "$binary_name"
  rm -f "$archive_path"
  chmod +x "$binary_path"
}

#==============================================================================
# TOOL INSTALLATION
#==============================================================================

install_archive_tool "syft" "$syft_archive" "$syft_checksum" "https://github.com/anchore/syft/releases/download/v1.45.1/${syft_archive}"
install_archive_tool "grype" "$grype_archive" "$grype_checksum" "https://github.com/anchore/grype/releases/download/v0.114.0/${grype_archive}"
install_archive_tool "gitleaks" "$gitleaks_archive" "$gitleaks_checksum" "https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/${gitleaks_archive}"
install_archive_tool "conftest" "$conftest_archive" "$conftest_checksum" "https://github.com/open-policy-agent/conftest/releases/download/v0.68.2/${conftest_archive}"
install_archive_tool "actionlint" "$actionlint_archive" "$actionlint_checksum" "https://github.com/rhysd/actionlint/releases/download/v1.7.12/${actionlint_archive}"

if [ ! -x "$hadolint_bin" ]; then
  hadolint_tmp="${tools_dir}/${hadolint_asset}"
  download_and_verify "https://github.com/hadolint/hadolint/releases/download/v2.14.0/${hadolint_asset}" "$hadolint_checksum" "$hadolint_tmp"
  mv "$hadolint_tmp" "$hadolint_bin"
  chmod +x "$hadolint_bin"
fi

#==============================================================================
# APPLICATION VALIDATION
#==============================================================================

npm test
npm --prefix app test

#==============================================================================
# WORKFLOW VALIDATION
#==============================================================================

"$actionlint_bin" "${repo_root}/.github/workflows/validate.yml"

#==============================================================================
# DOCKER VALIDATION
#==============================================================================

docker compose -f "${repo_root}/docker-compose.yml" config >/dev/null
"$hadolint_bin" "${repo_root}/app/Dockerfile"
docker build -t "$image_name" "${repo_root}/app"

#==============================================================================
# SECRET SCANNING
#==============================================================================

"$gitleaks_bin" dir "$repo_root" --no-banner --redact --report-format json --report-path "${artifacts_dir}/gitleaks.json"

#==============================================================================
# SBOM GENERATION
#==============================================================================

"$syft_bin" "$image_name" -o cyclonedx-json="${artifacts_dir}/sbom.cdx.json"

#==============================================================================
# VULNERABILITY SCANNING
#==============================================================================

"$grype_bin" "sbom:${artifacts_dir}/sbom.cdx.json" -o json --fail-on critical > "${artifacts_dir}/grype.json"

#==============================================================================
# POLICY VALIDATION
#==============================================================================

"$conftest_bin" test "${repo_root}/security/evidence/policy-input.json" --policy "${repo_root}/policies/conftest" --output json > "${artifacts_dir}/policy.json"

#==============================================================================
# RUNTIME VALIDATION
#==============================================================================

container_name="devsecops-supply-chain-lab-validation"
docker rm -f "$container_name" >/dev/null 2>&1 || true
docker run -d --name "$container_name" -p 18082:8080 "$image_name" >/dev/null

for attempt in 1 2 3 4 5 6 7 8 9 10; do
  if curl -fsS http://127.0.0.1:18082/health >/dev/null; then
    break
  fi
  sleep 1
done

curl -fsS http://127.0.0.1:18082/health >/dev/null
docker inspect "$container_name" --format '{{.Config.User}}' | grep -Fx node >/dev/null
docker rm -f "$container_name" >/dev/null

#==============================================================================
# VALIDATION RESULT
#==============================================================================

echo "DevSecOps supply chain lab validation completed"
