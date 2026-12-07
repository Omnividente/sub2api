#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C GIT_NO_REPLACE_OBJECTS=1
umask 022

usage() {
    cat <<'EOF'
RU_RELEASE_ROOT=/путь/вне/репозитория bash tools/build-ru-release.sh \
    <SHA официального релиза> <ru-vX.Y.Z-rN> [--gc=preview|--gc=apply]

Скрипт собирает текущий чистый HEAD для Linux amd64. Официальный тег vX.Y.Z
должен быть доступен локально. Если тег RU уже есть, он должен указывать на HEAD.
RU_RELEASE_OFFLINE=1 включает сборку без загрузки пакетов pnpm и модулей Go.
RU_PNPM_STORE_DIR задаёт путь к существующему или новому хранилищу pnpm.
GC по умолчанию показывает список. --gc=apply удаляет старые слоты проекта
после проверки кандидата и сохраняет два предыдущих выпуска и слоты с файлом .pin.
EOF
}

fatal() { printf 'Ошибка: %s\n' "$*" >&2; exit 1; }
log() { printf '%s\n' "$*" >&2; }

if [[ ${1:-} == --help ]]; then usage; exit 0; fi
if (( $# < 2 || $# > 3 )); then usage >&2; exit 2; fi
upstream_sha=$1
tag=$2
gc_mode=${3:---gc=preview}
tag_pattern='^ru-v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)-r([1-9][0-9]*)$'
[[ $upstream_sha =~ ^[0-9a-f]{40}$ ]] || fatal 'Укажите полный SHA официального коммита.'
[[ $tag =~ $tag_pattern ]] || fatal 'Укажите тег в формате ru-vX.Y.Z-rN.'
version=${tag#ru-v}
version=${version%-r*}
revision=${tag##*-}
[[ $gc_mode == --gc=preview || $gc_mode == --gc=apply ]] || fatal 'Ожидается --gc=preview или --gc=apply.'
[[ -n ${RU_RELEASE_ROOT:-} ]] || fatal 'Укажите RU_RELEASE_ROOT вне репозитория.'
offline=${RU_RELEASE_OFFLINE:-0}
[[ $offline == 0 || $offline == 1 ]] || fatal 'RU_RELEASE_OFFLINE должен быть 0 или 1.'
[[ $(uname -s)/$(uname -m) == Linux/x86_64 ]] || fatal 'Для проверки бинарного файла нужна система Linux amd64.'

release_root=$(realpath -m -- "$RU_RELEASE_ROOT")
store=${RU_PNPM_STORE_DIR:-}
if [[ -n $store ]]; then store=$(realpath -m -- "$store"); fi
repo=$(git -C "$(dirname -- "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
repo=$(realpath -- "$repo")
case "$release_root/" in "$repo/"*) fatal 'RU_RELEASE_ROOT должен быть вне репозитория.' ;; esac
cd -- "$repo"

commit=$(git rev-parse --verify HEAD)
changes=$(git status --porcelain=v1 --untracked-files=all --ignore-submodules=none)
[[ -z $changes ]] || fatal 'В репозитории есть незафиксированные изменения.'
[[ $(git rev-parse --verify HEAD) == "$commit" ]] || fatal 'HEAD изменился во время проверки исходников.'
official_ref="refs/tags/v$version"
[[ $(git rev-parse -q --verify "$official_ref^{commit}") == "$upstream_sha" ]] || fatal "Тег v$version должен указывать на официальный коммит $upstream_sha."
git merge-base --is-ancestor "$upstream_sha" "$commit" || fatal 'HEAD не наследует официальный коммит.'
for sha in "$upstream_sha" "$commit"; do
    [[ $(git show "$sha:backend/cmd/server/VERSION") == "$version" ]] || fatal "VERSION в $sha должен быть $version."
done
if git show-ref --verify --quiet "refs/tags/$tag"; then
    [[ $(git rev-parse --verify "refs/tags/$tag^{commit}") == "$commit" ]] || fatal "Тег $tag уже закреплён за другим коммитом."
fi

node_version=24.17.0
pnpm_version=9.15.9
go_version=1.27.4
build_type=ru
epoch=$(git show -s --format=%ct "$commit")
build_date=$(date -u -d "@$epoch" +%Y-%m-%dT%H:%M:%SZ)
asset="sub2api-$tag-linux-amd64.tar.gz"
inputs=$(printf '%s\n' sub2api-ru-release/v1 "$commit" "$upstream_sha" "$tag" "$build_date" \
    linux/amd64 "$build_type" "$node_version" "$pnpm_version" "$go_version" | sha256sum)
fingerprint=${inputs%% *}
metadata() {
    cat <<EOF
{
  "tag": "$tag",
  "ru_revision": "$revision",
  "upstream_version": "$version",
  "upstream_commit": "$upstream_sha",
  "commit": "$commit",
  "build_date": "$build_date",
  "build_type": "$build_type",
  "platform": "linux/amd64",
  "toolchain": {"node": "$node_version", "pnpm": "$pnpm_version", "go": "$go_version"},
  "input_sha256": "$fingerprint",
  "archive": "$asset"
}
EOF
}

slots="$release_root/sub2api-ru-releases"
slot="$slots/$tag"
partial="$slots/.partial"
marker=.sub2api-ru-owner
stage_id=sub2api-ru-release/v1:partial
owned() {
    local directory=$1 id=$2
    [[ -d $directory && ! -L $directory && -f $directory/$marker && ! -L $directory/$marker &&
        $(<"$directory/$marker") == "$id" ]]
}

case "$slots/" in "$repo/"*) fatal 'Каталог выпусков должен быть вне репозитория.' ;; esac
[[ ! -L $slots && ! -L $slots/.lock ]] || fatal 'Каталог выпусков и файл блокировки не должны быть символическими ссылками.'
mkdir -p -- "$slots"
exec 9>"$slots/.lock"
flock -x 9
if [[ -e $partial || -L $partial ]]; then
    owned "$partial" "$stage_id" || fatal "Незнакомый каталог временной сборки: $partial"
    rm -rf -- "$partial"
fi
mkdir -- "$partial"
trap 'rm -rf -- "$partial"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP
printf '%s\n' "$stage_id" > "$partial/$marker"

checksums() { (cd -- "$1" && sha256sum -- "$asset" build-info.json); }

build_package() (
    local source="$partial/source" package="$partial/package" candidate="$1" vite_var
    local -a pnpm_args
    [[ $(node --version) == "v$node_version" ]] || fatal "Нужен Node.js $node_version."
    [[ $(pnpm --version) == "$pnpm_version" ]] || fatal "Нужен pnpm $pnpm_version."
    export GOTOOLCHAIN=local GOENV=off GOWORK=off GOFLAGS='' GOEXPERIMENT=''
    [[ $(go version) == "go version go$go_version linux/amd64" ]] || fatal "Нужен Go $go_version для Linux amd64."

    mkdir -- "$source" "$package" "$candidate"
    git archive "$commit" -- backend frontend docs/legal LICENSE | tar -xf - -C "$source"
    export SOURCE_DATE_EPOCH="$epoch" CI=true
    unset NODE_ENV
    # Public bundles use the default same-origin API endpoints.
    for vite_var in "${!VITE_@}"; do unset "$vite_var"; done
    pnpm_args=(--frozen-lockfile --prod=false)
    if [[ -n $store ]]; then pnpm_args+=(--store-dir "$store"); fi
    if [[ $offline == 1 ]]; then
        pnpm_args+=(--offline)
        export GOPROXY=off GOSUMDB=off GONOPROXY=none GOVCS='*:off'
    else
        pnpm_args+=(--prefer-offline)
    fi
    (cd -- "$source/frontend" && pnpm install "${pnpm_args[@]}" && pnpm run build) >&2
    [[ -s $source/backend/internal/web/dist/index.html ]] || fatal 'Сборка интерфейса не создала index.html.'

    cd -- "$source/backend"
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 GOAMD64=v1 go build \
        -mod=readonly -tags embed -trimpath -buildvcs=false \
        -ldflags "-s -w -X main.Version=$version -X main.Commit=$commit -X main.Date=$build_date -X main.BuildType=$build_type" \
        -o "$package/sub2api" ./cmd/server
    mv -- "$source/LICENSE" "$source/backend/resources" "$package/"
    tar -C "$package" --sort=name --format=gnu --mtime="@$epoch" --owner=0 --group=0 --numeric-owner \
        -cf - -- sub2api LICENSE resources | gzip -n > "$candidate/$asset"
    metadata > "$candidate/build-info.json"
    checksums "$candidate" > "$candidate/SHA256SUMS"
)

verify_package() {
    local candidate=$1 file smoke="$partial/smoke"
    for file in "$asset" build-info.json SHA256SUMS; do
        [[ -f $candidate/$file && ! -L $candidate/$file ]] || fatal "Нет файла выпуска: $candidate/$file"
    done
    metadata | cmp -s - "$candidate/build-info.json" || fatal "Слот $tag закреплён за другими входами или его метаданные повреждены."
    checksums "$candidate" | cmp -s - "$candidate/SHA256SUMS" || fatal "Контрольные суммы выпуска $tag не совпадают."
    mkdir -- "$smoke"
    tar -xzf "$candidate/$asset" -C "$smoke" -- sub2api
    # Start the extracted binary with a fresh data directory to verify setup and embedded HTML.
    python3 - "$smoke" "Sub2API $version (commit: $commit, built: $build_date)" <<'PY'
import json
from pathlib import Path
import socket
import subprocess
import sys
import time
from urllib.error import URLError
from urllib.request import ProxyHandler, build_opener

cwd = Path(sys.argv[1])
binary = cwd / "sub2api"
env = {"LC_ALL": "C", "DATA_DIR": str(cwd), "SERVER_HOST": "127.0.0.1"}
version = subprocess.run([binary, "-version"], cwd=cwd, env=env, check=True,
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=10).stdout
expected = sys.argv[2].encode()
if not any(expected in line.split(b"\t") or line.endswith(expected) for line in version.splitlines()):
    sys.exit(f"Неожиданный вывод sub2api -version: {version.decode(errors='replace')}")

with socket.socket() as sock:
    sock.bind(("127.0.0.1", 0))
    port = sock.getsockname()[1]
env["SERVER_PORT"] = str(port)
request = build_opener(ProxyHandler({})).open
with (cwd / "server.log").open("w+") as log:
    server = subprocess.Popen([binary], cwd=cwd, env=env, stdout=log, stderr=log)
    try:
        deadline = time.monotonic() + 10
        url = f"http://127.0.0.1:{port}"
        while server.poll() is None and time.monotonic() < deadline:
            try:
                with request(url + "/setup/status", timeout=1) as response:
                    status = json.load(response)
                with request(url + "/", timeout=1) as response:
                    html = response.read()
            except (URLError, TimeoutError):
                time.sleep(0.1)
                continue
            if status.get("data", {}).get("needs_setup") is True and b'<div id="app">' in html:
                break
            sys.exit("Проверка установщика или встроенного интерфейса не прошла.")
        else:
            log.seek(0)
            sys.exit("Sub2API не запустился для проверки:\n" + log.read())
    finally:
        server.terminate()
        try:
            server.wait(timeout=2)
        except subprocess.TimeoutExpired:
            server.kill()
            server.wait()
PY
}

prune_old_slots() {
    local directory old found_current=0 retained=0
    # Exclude newer generations and retain the two newest unpinned rollback slots.
    while IFS= read -r old; do
        if [[ $old == "$tag" ]]; then found_current=1; continue; fi
        (( found_current )) || continue
        directory="$slots/$old"
        [[ ! -e $directory/.pin && ! -L $directory/.pin ]] || continue
        if (( retained < 2 )); then retained=$((retained + 1)); continue; fi
        if [[ $gc_mode == --gc=apply ]]; then
            log "Удаляю старый выпуск $directory"
            rm -rf -- "$directory"
        else
            log "GC (предпросмотр): $directory"
        fi
    done < <(
        for directory in "$slots"/ru-v*; do
            old=${directory##*/}
            if [[ $old =~ $tag_pattern ]] && owned "$directory" "sub2api-ru-release/v1:$old"; then
                printf '%s\n' "$old"
            fi
        done | sort -Vr
    )
}

if [[ -e $slot || -L $slot ]]; then
    owned "$slot" "sub2api-ru-release/v1:$tag" || fatal "Каталог $slot не принадлежит этому скрипту."
    verify_package "$slot"
    log "Использую проверенный выпуск $tag."
else
    candidate="$partial/candidate"
    build_package "$candidate"
    verify_package "$candidate"
    printf 'sub2api-ru-release/v1:%s\n' "$tag" > "$candidate/$marker"
    mv -T -- "$candidate" "$slot"
fi
prune_old_slots
printf '%s\n' "$slot"
