#!/usr/bin/env bash
# Persian RTL extension installer for Hermes WebUI.
# Usage:
#   ./install.sh                 install (Vazirmatn, bundled)
#   ./install.sh uninstall       remove (backs up first; add --purge --yes to delete)
#   ./install.sh status          show what is installed and where
#   curl -fsSL https://raw.githubusercontent.com/mortezabahmani/hermes-webui-persian-rtl/main/install.sh | bash
set -euo pipefail

EXT_ID="persian-rtl"
LEGACY_ID="vazir-persian-rtl"
REPO="mortezabahmani/hermes-webui-persian-rtl"
ARCHIVE_URL="${PERSIAN_RTL_ARCHIVE_URL:-https://github.com/${REPO}/archive/refs/heads/main.tar.gz}"
VERSION_FALLBACK="1.0.0"

ACTION="install"
FONT="vazirmatn"
IRANSANSX_DIR=""
EXT_DIR_OVERRIDE=""
STATE_DIR_OVERRIDE=""
RESTART=0
PURGE=0
YES=0
DRY_RUN=0
KEEP_LEGACY=0
TMP_WORK=""

cleanup() {
  if [ -n "${TMP_WORK}" ] && [ -d "${TMP_WORK}" ]; then
    rm -rf "${TMP_WORK}"
  fi
}
trap cleanup EXIT

usage() {
  cat <<'EOF'
Persian RTL extension installer for Hermes WebUI

Usage:
  ./install.sh [install] [options]
  ./install.sh uninstall [options]
  ./install.sh status

Options:
  --font vazirmatn|iransansx   Chat font (default: vazirmatn)
  --iransansx-dir DIR          Local IranSansX TTF directory (required with --font iransansx,
                               unless the files are already in the installed extension)
  --state-dir DIR              WebUI state dir (default: auto-detect, usually ~/.hermes/webui)
  --extensions-dir DIR         Extensions root (default: <state-dir>/extensions)
  --restart                    Restart the hermes-webui systemd unit after the change
  --purge                      uninstall: delete files instead of backing them up
  --yes                        Confirm destructive removal with --purge
  --keep-legacy                Keep an existing vazir-persian-rtl install in place
  --dry-run                    Print the plan and change nothing
  -h, --help                   This help

After installing, open Settings -> Preferences in WebUI and turn on
"Right-to-left chat layout", then hard-reload the page once.
EOF
}

die() {
  echo "error: $*" >&2
  exit 1
}

need_python() {
  command -v python3 >/dev/null 2>&1 || die "python3 is required (it registers the extension in the WebUI state dir)."
  command -v curl >/dev/null 2>&1 || die "curl is required to download the extension when not run from a clone."
  command -v tar >/dev/null 2>&1 || die "tar is required."
}

resolve_state_dir() {
  if [ -n "${STATE_DIR_OVERRIDE}" ]; then
    echo "${STATE_DIR_OVERRIDE}"
  elif [ -n "${HERMES_WEBUI_STATE_DIR:-}" ]; then
    echo "${HERMES_WEBUI_STATE_DIR}"
  elif [ -n "${HERMES_HOME:-}" ] && [ -d "${HERMES_HOME}/webui" ]; then
    echo "${HERMES_HOME}/webui"
  elif command -v getent >/dev/null 2>&1 && svc_home="$(getent passwd hermes 2>/dev/null | cut -d: -f6)" && [ -n "${svc_home}" ] && [ -d "${svc_home}/.hermes/webui" ]; then
    echo "${svc_home}/.hermes/webui"
  elif [ -d "${HOME}/.hermes/webui" ]; then
    echo "${HOME}/.hermes/webui"
  elif [ -n "${HERMES_HOME:-}" ]; then
    echo "${HERMES_HOME}/webui"
  else
    echo "${HOME}/.hermes/webui"
  fi
}

resolve_ext_root() {
  if [ -n "${EXT_DIR_OVERRIDE}" ]; then
    echo "${EXT_DIR_OVERRIDE}"
  elif [ -n "${HERMES_WEBUI_EXTENSION_DIR:-}" ]; then
    echo "${HERMES_WEBUI_EXTENSION_DIR}"
  else
    echo "$1/extensions"
  fi
}

resolve_src() {
  local script_path="${BASH_SOURCE[0]:-}"
  if [ -n "${script_path}" ] && [ -f "${script_path}" ]; then
    local script_dir
    script_dir="$(cd "$(dirname "${script_path}")" && pwd)"
    if [ -f "${script_dir}/extension/manifest.json" ]; then
      echo "${script_dir}/extension"
      return
    fi
    if [ -f "${script_dir}/manifest.json" ] && [ -d "${script_dir}/assets" ]; then
      echo "${script_dir}"
      return
    fi
  fi
  TMP_WORK="$(mktemp -d)"
  echo "Downloading extension from ${ARCHIVE_URL}" >&2
  curl -fsSL "${ARCHIVE_URL}" -o "${TMP_WORK}/repo.tar.gz"
  tar xzf "${TMP_WORK}/repo.tar.gz" -C "${TMP_WORK}"
  local found
  found="$(find "${TMP_WORK}" -maxdepth 3 -path '*/extension/manifest.json' | head -n 1)"
  [ -n "${found}" ] || die "Could not find extension/manifest.json in the downloaded archive."
  echo "$(dirname "${found}")"
}

ext_version() {
  python3 - "$1" "${VERSION_FALLBACK}" <<'PY'
import json, sys
from pathlib import Path
src = Path(sys.argv[1])
fallback = sys.argv[2]
try:
    print(json.loads((src / "extension.json").read_text(encoding="utf-8")).get("version") or fallback)
except Exception:
    print(fallback)
PY
}

register_ext() {
  # $1=state dir, $2=ext id, $3=version, $4=target dir (files are collected from disk)
  python3 - "$1" "$2" "$3" "$4" <<'PY'
import json, os, sys
from datetime import datetime, timezone
from pathlib import Path

state = Path(sys.argv[1]); ext_id = sys.argv[2]; version = sys.argv[3]; target = Path(sys.argv[4])
state.mkdir(parents=True, exist_ok=True)

def load(path, default):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return default

def save_atomic(path, data):
    tmp = path.with_name(f".{path.name}.{os.getpid()}.tmp")
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, path)

files = sorted(str(p.relative_to(target)) for p in target.rglob("*") if p.is_file())
install_file = state / "extension-install-manifest.json"
manifest = load(install_file, {"version": 1, "installed": {}})
if not isinstance(manifest, dict) or not isinstance(manifest.get("installed"), dict):
    manifest = {"version": 1, "installed": {}}
manifest["version"] = 1
manifest["installed"][ext_id] = {
    "version": version,
    "files": files,
    "installed_at": datetime.now(timezone.utc).isoformat().replace("+00:00", "Z"),
}
save_atomic(install_file, manifest)

overrides_file = state / "extension-overrides.json"
overrides = load(overrides_file, {"version": 1, "disabled_extensions": [], "sidecar_proxy_consents": {}})
if isinstance(overrides, dict):
    disabled = overrides.get("disabled_extensions")
    if isinstance(disabled, list) and ext_id in disabled:
        overrides["disabled_extensions"] = [x for x in disabled if x != ext_id]
        save_atomic(overrides_file, overrides)
print(f"registered {ext_id}@{version} ({len(files)} files)")
PY
}

unregister_ext() {
  # $1=state dir, $2=ext id
  python3 - "$1" "$2" <<'PY'
import json, os, sys
from pathlib import Path
state = Path(sys.argv[1]); ext_id = sys.argv[2]

def load(path, default):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return default

def save_atomic(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(f".{path.name}.{os.getpid()}.tmp")
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, path)

install_file = state / "extension-install-manifest.json"
manifest = load(install_file, {"version": 1, "installed": {}})
if isinstance(manifest, dict) and isinstance(manifest.get("installed"), dict):
    manifest["installed"].pop(ext_id, None)
    save_atomic(install_file, manifest)

overrides_file = state / "extension-overrides.json"
overrides = load(overrides_file, {"version": 1, "disabled_extensions": [], "sidecar_proxy_consents": {}})
if isinstance(overrides, dict):
    disabled = overrides.get("disabled_extensions")
    if isinstance(disabled, list) and ext_id in disabled:
        overrides["disabled_extensions"] = [x for x in disabled if x != ext_id]
        save_atomic(overrides_file, overrides)
print(f"unregistered {ext_id}")
PY
}

chown_if_hermes() {
  if [ "$(id -u)" = "0" ] && id hermes >/dev/null 2>&1; then
    chown -R hermes:hermes "$@" 2>/dev/null || true
  fi
}

pick_font_file() {
  # $1=dir, $2=weight token (Regular|Medium|Bold), $3=alt token for semibold (optional)
  # Exact IRANSansX-<weight>.ttf names win; generic fallbacks skip the
  # FaNum/NoEn variants and unrelated families.
  local dir="$1" token="$2" alt="${3:-}"
  local exact="" hit=""
  for name in "IRANSansX-${token}.ttf" "IRANSansX${token}.ttf"; do
    if [ -f "${dir}/${name}" ]; then
      exact="${dir}/${name}"
      break
    fi
  done
  if [ -z "${exact}" ] && [ -n "${alt}" ]; then
    for name in "IRANSansX-${alt}.ttf" "IRANSansX${alt}.ttf"; do
      if [ -f "${dir}/${name}" ]; then
        exact="${dir}/${name}"
        break
      fi
    done
  fi
  if [ -n "${exact}" ]; then
    echo "${exact}"
    return
  fi
  hit="$(find "${dir}" -maxdepth 1 -type f -iname "*${token}*.ttf" \
    ! -iname '*FaNum*' ! -iname '*NoEn*' ! -iname '*Yekan*' ! -iname '*Web*' 2>/dev/null | sort | head -n 1)"
  if [ -z "${hit}" ] && [ -n "${alt}" ]; then
    hit="$(find "${dir}" -maxdepth 1 -type f -iname "*${alt}*.ttf" \
      ! -iname '*FaNum*' ! -iname '*NoEn*' ! -iname '*Yekan*' ! -iname '*Web*' 2>/dev/null | sort | head -n 1)"
  fi
  echo "${hit}"
}

maybe_restart() {
  if [ "${RESTART}" != "1" ]; then
    return
  fi
  if command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files hermes-webui.service >/dev/null 2>&1; then
    echo "Restarting hermes-webui..."
    systemctl restart hermes-webui || echo "warning: systemctl restart failed; restart the service yourself." >&2
  else
    echo "warning: hermes-webui systemd unit not found; restart WebUI yourself if needed." >&2
  fi
}

do_status() {
  local state_dir ext_root target
  state_dir="$(resolve_state_dir)"
  ext_root="$(resolve_ext_root "${state_dir}")"
  target="${ext_root}/${EXT_ID}"
  echo "state dir:     ${state_dir}"
  echo "extensions:    ${ext_root}"
  if [ -d "${target}" ]; then
    echo "installed:     yes (${target})"
    if [ -f "${target}/extension.json" ]; then
      echo "version:       $(ext_version "${target}")"
    fi
    if grep -q "IranSansX" "${target}/assets/persian-rtl.css" 2>/dev/null; then
      echo "font:          iransansx (local override)"
    else
      echo "font:          vazirmatn (bundled)"
    fi
  else
    echo "installed:     no"
  fi
  if [ -f "${state_dir}/extension-install-manifest.json" ] && \
     grep -q "\"${EXT_ID}\"" "${state_dir}/extension-install-manifest.json"; then
    echo "registered:    yes"
  else
    echo "registered:    no"
  fi
}

do_install() {
  need_python
  local state_dir ext_root target src version
  state_dir="$(resolve_state_dir)"
  ext_root="$(resolve_ext_root "${state_dir}")"
  target="${ext_root}/${EXT_ID}"
  src="$(resolve_src)"
  [ -f "${src}/manifest.json" ] || die "extension source not found (looked for ${src}/manifest.json)."
  version="$(ext_version "${src}")"

  # Resolve IranSansX inputs before touching anything.
  local iran_regular="" iran_medium="" iran_semi="" iran_bold=""
  if [ "${FONT}" = "iransansx" ]; then
    local font_source=""
    if [ -n "${IRANSANSX_DIR}" ]; then
      font_source="${IRANSANSX_DIR}"
    elif [ -d "${target}/assets/fonts" ]; then
      font_source="${target}/assets/fonts"
    else
      die "No IranSansX files found. Pass --iransansx-dir DIR with Regular/Medium/DemiBold/Bold TTFs."
    fi
    iran_regular="$(pick_font_file "${font_source}" Regular)"
    iran_medium="$(pick_font_file "${font_source}" Medium)"
    iran_semi="$(pick_font_file "${font_source}" DemiBold SemiBold)"
    iran_bold="$(pick_font_file "${font_source}" Bold)"
    [ -n "${iran_regular}" ] || die "IranSansX Regular TTF not found in ${font_source}."
    [ -n "${iran_medium}" ] || die "IranSansX Medium TTF not found in ${font_source}."
    [ -n "${iran_semi}" ] || die "IranSansX DemiBold/SemiBold TTF not found in ${font_source}."
    [ -n "${iran_bold}" ] || die "IranSansX Bold TTF not found in ${font_source}."
  elif [ "${FONT}" != "vazirmatn" ]; then
    die "Unknown --font value: ${FONT} (use vazirmatn or iransansx)."
  fi

  if [ "${DRY_RUN}" = "1" ]; then
    echo "dry-run: state dir    = ${state_dir}"
    echo "dry-run: extensions   = ${ext_root}"
    echo "dry-run: source       = ${src}"
    echo "dry-run: install to   = ${target} (version ${version})"
    echo "dry-run: font         = ${FONT}"
    if [ "${FONT}" = "iransansx" ]; then
      echo "dry-run: fonts        = Regular:${iran_regular} Medium:${iran_medium} SemiBold:${iran_semi} Bold:${iran_bold}"
    fi
    echo "dry-run: legacy ${LEGACY_ID} kept = ${KEEP_LEGACY}"
    echo "dry-run: no changes made."
    return
  fi

  mkdir -p "${ext_root}" "${state_dir}/extension-backups"
  local stamp backups
  stamp="$(date +%Y%m%d%H%M%S)"
  backups="${state_dir}/extension-backups"

  if [ "${KEEP_LEGACY}" != "1" ] && [ -d "${ext_root}/${LEGACY_ID}" ]; then
    echo "Backing up legacy extension ${LEGACY_ID} -> ${backups}/${LEGACY_ID}-${stamp}"
    mv "${ext_root}/${LEGACY_ID}" "${backups}/${LEGACY_ID}-${stamp}"
    unregister_ext "${state_dir}" "${LEGACY_ID}"
  fi

  if [ -d "${target}" ]; then
    echo "Backing up existing ${EXT_ID} -> ${backups}/${EXT_ID}-${stamp}"
    mv "${target}" "${backups}/${EXT_ID}-${stamp}"
  fi

  mkdir -p "${target}"
  cp -R "${src}/." "${target}/"

  if [ "${FONT}" = "iransansx" ]; then
    mkdir -p "${target}/assets/fonts"
    cp "${iran_regular}" "${target}/assets/fonts/IRANSansX-Regular.ttf"
    cp "${iran_medium}" "${target}/assets/fonts/IRANSansX-Medium.ttf"
    cp "${iran_semi}" "${target}/assets/fonts/IRANSansX-DemiBold.ttf"
    cp "${iran_bold}" "${target}/assets/fonts/IRANSansX-Bold.ttf"
    cat >> "${target}/assets/persian-rtl.css" <<'CSS'

/* Local font override (installer --font iransansx). Files are user-supplied
   and stay on this machine; they are not part of the public repository. */
@font-face {
  font-family: 'IranSansX';
  src: url('/extensions/persian-rtl/assets/fonts/IRANSansX-Regular.ttf') format('truetype');
  font-weight: 400;
  font-style: normal;
  font-display: swap;
}
@font-face {
  font-family: 'IranSansX';
  src: url('/extensions/persian-rtl/assets/fonts/IRANSansX-Medium.ttf') format('truetype');
  font-weight: 500;
  font-style: normal;
  font-display: swap;
}
@font-face {
  font-family: 'IranSansX';
  src: url('/extensions/persian-rtl/assets/fonts/IRANSansX-DemiBold.ttf') format('truetype');
  font-weight: 600;
  font-style: normal;
  font-display: swap;
}
@font-face {
  font-family: 'IranSansX';
  src: url('/extensions/persian-rtl/assets/fonts/IRANSansX-Bold.ttf') format('truetype');
  font-weight: 700;
  font-style: normal;
  font-display: swap;
}
:root {
  --persian-rtl-font: 'IranSansX', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
}
CSS
  fi

  find "${target}" -type d -exec chmod 755 {} +
  find "${target}" -type f -exec chmod 644 {} +
  register_ext "${state_dir}" "${EXT_ID}" "${version}" "${target}"
  chown_if_hermes "${target}" "${state_dir}/extension-install-manifest.json" "${state_dir}/extension-overrides.json" 2>/dev/null || true
  maybe_restart

  echo
  echo "Installed ${EXT_ID} ${version} (font: ${FONT}) at ${target}"
  echo "Next: WebUI -> Settings -> Preferences -> turn on 'Right-to-left chat layout', then hard-reload the page."
  echo "Check it in WebUI under Settings -> Extensions."
}

do_uninstall() {
  need_python
  local state_dir ext_root target
  state_dir="$(resolve_state_dir)"
  ext_root="$(resolve_ext_root "${state_dir}")"
  target="${ext_root}/${EXT_ID}"

  if [ "${DRY_RUN}" = "1" ]; then
    echo "dry-run: would remove ${target} (purge=${PURGE}) and unregister ${EXT_ID} from ${state_dir}."
    return
  fi

  if [ "${PURGE}" = "1" ] && [ "${YES}" != "1" ]; then
    die "--purge deletes files. Re-run with --yes to confirm, or drop --purge to back up instead."
  fi

  if [ -d "${target}" ]; then
    if [ "${PURGE}" = "1" ]; then
      echo "Deleting ${target}"
      rm -rf "${target}"
    else
      local stamp dest
      stamp="$(date +%Y%m%d%H%M%S)"
      dest="${state_dir}/extension-backups/${EXT_ID}-${stamp}"
      mkdir -p "$(dirname "${dest}")"
      echo "Backing up ${target} -> ${dest}"
      mv "${target}" "${dest}"
    fi
  else
    echo "Nothing installed at ${target}; cleaning registration anyway."
  fi

  unregister_ext "${state_dir}" "${EXT_ID}"
  chown_if_hermes "${state_dir}/extension-install-manifest.json" "${state_dir}/extension-overrides.json" 2>/dev/null || true
  maybe_restart
  echo "Removed ${EXT_ID}. Hard-reload WebUI once to drop the old assets."
  if [ "${PURGE}" != "1" ]; then
    echo "Backup kept under ${state_dir}/extension-backups/ — delete it manually when you no longer need it."
  fi
}

# ---- arg parsing -----------------------------------------------------------
POSITIONAL=()
while [ $# -gt 0 ]; do
  case "$1" in
    install|uninstall|status)
      ACTION="$1"; shift ;;
    --font)
      [ $# -ge 2 ] || die "--font needs a value."
      FONT="$2"; shift 2 ;;
    --font=*)
      FONT="${1#--font=}"; shift ;;
    --iransansx-dir)
      [ $# -ge 2 ] || die "--iransansx-dir needs a value."
      IRANSANSX_DIR="$2"; shift 2 ;;
    --iransansx-dir=*)
      IRANSANSX_DIR="${1#--iransansx-dir=}"; shift ;;
    --state-dir)
      [ $# -ge 2 ] || die "--state-dir needs a value."
      STATE_DIR_OVERRIDE="$2"; shift 2 ;;
    --state-dir=*)
      STATE_DIR_OVERRIDE="${1#--state-dir=}"; shift ;;
    --extensions-dir)
      [ $# -ge 2 ] || die "--extensions-dir needs a value."
      EXT_DIR_OVERRIDE="$2"; shift 2 ;;
    --extensions-dir=*)
      EXT_DIR_OVERRIDE="${1#--extensions-dir=}"; shift ;;
    --restart)
      RESTART=1; shift ;;
    --purge)
      PURGE=1; shift ;;
    --yes|-y)
      YES=1; shift ;;
    --keep-legacy)
      KEEP_LEGACY=1; shift ;;
    --dry-run)
      DRY_RUN=1; shift ;;
    -h|--help)
      usage; exit 0 ;;
    *)
      POSITIONAL+=("$1"); shift ;;
  esac
done

if [ "${#POSITIONAL[@]}" -gt 0 ]; then
  die "Unknown arguments: ${POSITIONAL[*]} (try --help)."
fi

case "${ACTION}" in
  install) do_install ;;
  uninstall) do_uninstall ;;
  status) do_status ;;
  *) die "Unknown action: ${ACTION}" ;;
esac
