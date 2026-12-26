#!/usr/bin/env bash
# Napcat-Plus Beta one-command installer.
#
#   curl -fsSL https://raw.githubusercontent.com/ljy2231/napcat-plus-beta/main/deploy/install.sh | bash
#
# Environment overrides:
#   NAPCAT_PLUS_IMAGE  image reference (default ghcr.io/ljy2231/napcat-plus-beta:v0.6.1)
#   NAPCAT_PLUS_DIR    install directory (default /opt/napcat-plus-beta)
#   NAPCAT_PLUS_PORT   host port for the WebUI (default 6100)
#   NAPCAT_PLUS_BIND   host bind address (default 0.0.0.0; use 127.0.0.1 behind a proxy)
#   NAPCAT_PLUS_TOKEN  existing WebUI token to reuse instead of generating one
#   NAPCAT_PLUS_MIRROR direct (default without TTY), official, or a supported mirror URL
# Embedded helper is only this repository's deploy/install-mirrors.py compressed.
# Regenerate after edits: python3 deploy/install-mirrors.py sync
set -euo pipefail

# BEGIN EMBEDDED INSTALL MIRRORS
MIRROR_HELPER_GZIP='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'
# END EMBEDDED INSTALL MIRRORS

IMAGE="${NAPCAT_PLUS_IMAGE:-ghcr.io/ljy2231/napcat-plus-beta:v0.6.1}"
DIR="${NAPCAT_PLUS_DIR:-/opt/napcat-plus-beta}"
PORT="${NAPCAT_PLUS_PORT:-6100}"
BIND="${NAPCAT_PLUS_BIND:-0.0.0.0}"

say() { printf '%s\n' "$*"; }
fail() { printf '错误: %s\n' "$*" >&2; exit 1; }

# Verify pinned official releases before starting a container. Custom images and
# non-version tags retain their existing behavior.
verify_image_version() {
  local ref="$1" tag_version actual
  [[ "$ref" == ghcr.io/ljy2231/napcat-plus-beta:* ]] || return 0
  tag_version="${ref##*:}"
  tag_version="${tag_version#v}"
  [[ "$tag_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 0
  actual="$(docker image inspect "$ref" --format '{{range .Config.Env}}{{println .}}{{end}}' 2>/dev/null | sed -n 's/^NAPCAT_PLUS_VERSION=//p' | head -n1 || true)"
  [[ -n "$actual" ]] || fail '无法确认镜像的版本，已停止。请检查镜像。'
  [[ "$actual" == "$tag_version" ]] || fail "镜像版本为 $actual，与请求的 $tag_version 不一致，已停止。"
  say "已校验镜像版本：$actual"
}

# Only accept literal values that Compose will not interpolate or reinterpret.
valid_token() { local LC_ALL=C; [[ "$1" =~ ^[a-zA-Z0-9_./:@+=-]+$ ]]; }
valid_tz() { local LC_ALL=C; [[ "$1" =~ ^[a-zA-Z0-9_./:+-]+$ ]]; }

read_existing_env() {
  local LC_ALL=C line value key seen_token=0 seen_tz=0
  local assignment_re='^[[:space:]]*(export[[:space:]]+)?(WEBUI_TOKEN|TZ)[[:space:]]*=(.*)$'
  local bare_re='^([a-zA-Z0-9_./:@+=-]+)([[:space:]]+(#.*)?)?$'
  local single_re="^'([a-zA-Z0-9_./:@+=-]+)'[[:space:]]*(#.*)?$"
  local double_re='^"([a-zA-Z0-9_./:@+=-]+)"[[:space:]]*(#.*)?$'
  WEBUI_TOKEN=''
  ENV_TZ=''
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" =~ $assignment_re ]] || continue
    key="${BASH_REMATCH[2]}"
    value="${BASH_REMATCH[3]}"
    value="${value#"${value%%[![:space:]]*}"}"
    if [[ "$value" =~ $bare_re || "$value" =~ $single_re || "$value" =~ $double_re ]]; then
      value="${BASH_REMATCH[1]}"
    else
      fail "$ENV_FILE 中 $key 不是支持的安全字面值；请检查配置。"
    fi
    case "$key" in
      WEBUI_TOKEN)
        (( seen_token == 0 )) || fail "$ENV_FILE 中 WEBUI_TOKEN 重复。"
        valid_token "$value" || fail "$ENV_FILE 中 WEBUI_TOKEN 无效。"
        WEBUI_TOKEN="$value"; seen_token=1 ;;
      TZ)
        (( seen_tz == 0 )) || fail "$ENV_FILE 中 TZ 重复。"
        valid_tz "$value" || fail "$ENV_FILE 中 TZ 无效。"
        ENV_TZ="$value"; seen_tz=1 ;;
    esac
  done < "$ENV_FILE"
  (( seen_token == 1 )) || fail "$ENV_FILE 中缺少 WEBUI_TOKEN。"
}

say "=== Napcat-Plus Beta 一键安装 ==="

# --- prerequisites -----------------------------------------------------------
command -v docker >/dev/null 2>&1 || fail "未找到 docker。请先安装 Docker: https://docs.docker.com/engine/install/"
if docker compose version >/dev/null 2>&1; then
  DC=(docker compose)
elif command -v docker-compose >/dev/null 2>&1; then
  DC=(docker-compose)
else
  fail "未找到 docker compose 插件，请安装 compose v2。"
fi
docker info >/dev/null 2>&1 || fail "当前用户无权访问 Docker，请用 root 或把用户加入 docker 组。"

if [[ ! "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
  fail "端口无效: $PORT"
fi
if ss -ltn 2>/dev/null | awk '{print $4}' | grep -qE "[:.]${PORT}$"; then
  say "警告: 宿主机端口 ${PORT} 似乎已被占用，启动可能失败。可用 NAPCAT_PLUS_PORT 指定其他端口。"
fi

# --- layout ------------------------------------------------------------------
umask 077
mkdir -p "$DIR" || fail "无法创建安装目录 $DIR；请用 root 运行或先授予目录写权限。"
DIR="$(cd "$DIR" && pwd -P)"
[[ "$DIR" != /opt/napcat-plus ]] || fail '不能将 Beta 安装到正式版默认数据目录，请使用独立目录。'
mkdir -p "$DIR/qq" "$DIR/config" "$DIR/plugins"
cd "$DIR"

ENV_FILE="$DIR/.env"
if [[ -f "$ENV_FILE" ]]; then
  say "检测到已有配置，沿用 $ENV_FILE（不会覆盖 Token 或数据）。"
  read_existing_env
else
  if [[ -n "${NAPCAT_PLUS_TOKEN:-}" ]]; then
    WEBUI_TOKEN="$NAPCAT_PLUS_TOKEN"
  else
    WEBUI_TOKEN="$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  fi
  ENV_TZ="${TZ:-Asia/Shanghai}"
  valid_token "$WEBUI_TOKEN" || fail "NAPCAT_PLUS_TOKEN 无效：仅支持字母、数字及 _ . / : @ + = -。"
  valid_tz "$ENV_TZ" || fail "TZ 无效：仅支持字母、数字及 _ . / : + -。"
  umask 077
  cat > "$ENV_FILE" <<EOF
WEBUI_TOKEN=${WEBUI_TOKEN}
TZ=${ENV_TZ}
EOF
  chmod 600 "$ENV_FILE"
  say "已生成 WebUI 管理 Token 并写入 $ENV_FILE（权限 600）。"
fi

# All interactive reads use the controlling terminal, never the piped script stdin.
MIRROR="${NAPCAT_PLUS_MIRROR:-}"
[[ "$MIRROR" != select ]] || fail 'NAPCAT_PLUS_MIRROR 不支持 select；请填写 direct、official 或候选 URL。'
MIRROR_TMP=''
cleanup_mirror() {
  if [[ -n "$MIRROR_TMP" && "$MIRROR_TMP" == /tmp/napcat-install-mirror.* && -d "$MIRROR_TMP" && ! -L "$MIRROR_TMP" ]]; then
    rm -rf -- "$MIRROR_TMP"
  fi
}
trap cleanup_mirror EXIT
if [[ -z "$MIRROR" ]]; then
  answer=''
  if { true </dev/tty; } 2>/dev/null; then
    printf '是否使用镜像站拉取（y/N）: ' >/dev/tty
    IFS= read -r answer </dev/tty || answer=''
  fi
  if [[ "$answer" == y || "$answer" == Y ]]; then MIRROR='select'; else MIRROR='direct'; fi
fi
case "$MIRROR" in
  direct|official) MIRROR='direct' ;;
  select|https://hub.002230.xyz:50000|https://hub.002230.xyz:50000/|https://hub.mcydc.xyz|https://hub.mcydc.xyz/|https://ghcr.nju.edu.cn|https://ghcr.nju.edu.cn/|https://ghcr.dockerproxy.net|https://ghcr.dockerproxy.net/)
    [[ "$IMAGE" =~ ^ghcr\.io/ljy2231/napcat-plus-beta:v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || fail '镜像站仅支持 Beta vX.Y.Z 镜像；自定义镜像请使用 NAPCAT_PLUS_MIRROR=direct。'
    command -v python3 >/dev/null 2>&1 || fail '使用镜像站需要 Python 3；可安装 Python 3 或设置 NAPCAT_PLUS_MIRROR=direct。'
    MIRROR_TMP="$(mktemp -d /tmp/napcat-install-mirror.XXXXXXXX)"
    python3 -c 'import base64,gzip,sys; from pathlib import Path; Path(sys.argv[1]).write_bytes(gzip.decompress(base64.b64decode(sys.argv[2])))' "$MIRROR_TMP/helper.py" "$MIRROR_HELPER_GZIP" || fail '无法准备镜像站检测工具。'
    say '正在检测代理...'
    if ! python3 "$MIRROR_TMP/helper.py" probe --image "$IMAGE" --output "$MIRROR_TMP/probe.json"; then
      say '无法完成官方摘要校验，镜像站不可用。'
      if [[ "$MIRROR" == select ]]; then
        printf '输入 0 使用官方直连，其他输入退出（默认 0）: ' >/dev/tty
        selection=''; IFS= read -r selection </dev/tty || selection=''
        [[ -z "$selection" || "$selection" == 0 ]] || fail '已取消安装。'
        MIRROR='direct'
      else
        fail '指定镜像站检测失败；未自动回退直连。可显式设置 NAPCAT_PLUS_MIRROR=direct。'
      fi
    elif [[ "$MIRROR" == select ]]; then
      printf '请选择镜像站序号（默认 0）: ' >/dev/tty
      selection=''; IFS= read -r selection </dev/tty || selection=''
      case "$selection" in
        ''|0) MIRROR='direct' ;;
        1) MIRROR='https://hub.002230.xyz:50000/' ;;
        2) MIRROR='https://hub.mcydc.xyz/' ;;
        3) MIRROR='https://ghcr.nju.edu.cn/' ;;
        4) MIRROR='https://ghcr.dockerproxy.net/' ;;
        *) fail '无效镜像站序号，已停止。' ;;
      esac
    else
      MIRROR="${MIRROR%/}/"
    fi
    ;;
  *) fail 'NAPCAT_PLUS_MIRROR 必须是 direct、official 或列表中的候选镜像站 URL。' ;;
esac
if [[ "$MIRROR" != direct ]]; then
  say "使用镜像站：$MIRROR"
fi

# --- run ---------------------------------------------------------------------
say "拉取镜像 ${IMAGE} ..."
if [[ "$MIRROR" == direct ]]; then
  docker pull "$IMAGE"
else
  python3 "$MIRROR_TMP/helper.py" pull --image "$IMAGE" --mirror "$MIRROR" --probe "$MIRROR_TMP/probe.json" || fail '镜像站拉取或摘要校验失败；未自动回退直连，原容器不会启动或重建。'
fi
verify_image_version "$IMAGE"

# Do not overwrite an existing Compose deployment until the new image is verified.
cat > "$DIR/compose.yaml" <<EOF
name: napcat-plus-beta
services:
  napcat:
    image: ${IMAGE}
    container_name: napcat-plus-beta
    hostname: napcat-plus-beta
    restart: unless-stopped
    env_file:
      - .env
    environment:
      NAPCAT_PLUS_PINNED: "1"
    ports:
      - "${BIND}:${PORT}:6099"
    volumes:
      - ./qq:/app/.config/QQ
      - ./config:/app/napcat/config
      - ./plugins:/app/napcat/plugins
    stop_grace_period: 30s
    healthcheck:
      test: ["CMD-SHELL", "curl -fsS http://127.0.0.1:6099/webui/ >/dev/null || exit 1"]
      interval: 30s
      timeout: 5s
      start_period: 45s
      retries: 3
EOF

say "启动容器 ..."
"${DC[@]}" -f "$DIR/compose.yaml" up -d

say "等待 WebUI 就绪 ..."
READY=0
for _ in $(seq 1 60); do
  if curl -fsS "http://127.0.0.1:${PORT}/webui/" >/dev/null 2>&1; then
    READY=1
    break
  fi
  sleep 2
done

IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
[[ -n "$IP" ]] || IP="<服务器IP>"

if (( READY == 1 )); then
  say ""
  say "✅ Napcat-Plus Beta 已启动"
else
  say ""
  say "⚠️  WebUI 尚未响应，查看日志: ${DC[*]} -f $DIR/compose.yaml logs -f"
fi
say "   访问地址 : http://${IP}:${PORT}/webui/"
say "   WebUI Token: ${WEBUI_TOKEN}   （也保存在 ${ENV_FILE}）"
say "   数据目录 : ${DIR}/{qq,config,plugins}"
say ""
say "首次进入后：QQ 登录页扫码登录 → 如需 GSCore，在「GSCore 连接」页填写 ws://<服务名>:8765 并启用。"
say "安全提示：管理端默认监听 ${BIND}:${PORT}。公网使用请配强 Token、限制来源 IP 或放在 HTTPS 反向代理后。"
say ""
say "常用命令："
say "  停止    : ${DC[*]} -f $DIR/compose.yaml stop"
say "  启动    : ${DC[*]} -f $DIR/compose.yaml start"
say "  更新    : ${DC[*]} -f $DIR/compose.yaml pull && ${DC[*]} -f $DIR/compose.yaml up -d"
say "  日志    : ${DC[*]} -f $DIR/compose.yaml logs -f"
say ""
say "注意：不要执行 down -v；数据在 ${DIR} 的绑定目录中，删除容器不会清除账号数据。"
say "升级 Beta 请备份数据后重新运行 Beta 安装脚本，不要启用正式版宿主更新器。"
