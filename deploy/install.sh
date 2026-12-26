#!/usr/bin/env bash
# Napcat-Plus one-command installer.
#
#   curl -fsSL https://raw.githubusercontent.com/ljy2231/Napcat-Plus/main/deploy/install.sh | bash
#
# Environment overrides:
#   NAPCAT_PLUS_IMAGE  image reference (default ghcr.io/ljy2231/napcat-plus:v0.5.6)
#   NAPCAT_PLUS_DIR    install directory (default /opt/napcat-plus)
#   NAPCAT_PLUS_PORT   host port for the WebUI (default 6099)
#   NAPCAT_PLUS_BIND   host bind address (default 0.0.0.0; use 127.0.0.1 behind a proxy)
#   NAPCAT_PLUS_TOKEN  existing WebUI token to reuse instead of generating one
#   NAPCAT_PLUS_MIRROR direct (default without TTY), official, or a supported mirror URL
# Embedded helper is only this repository's deploy/install-mirrors.py compressed.
# Regenerate after edits: python3 deploy/install-mirrors.py sync
set -euo pipefail

# BEGIN EMBEDDED INSTALL MIRRORS
MIRROR_HELPER_GZIP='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'
# END EMBEDDED INSTALL MIRRORS

IMAGE="${NAPCAT_PLUS_IMAGE:-ghcr.io/ljy2231/napcat-plus:v0.5.6}"
DIR="${NAPCAT_PLUS_DIR:-/opt/napcat-plus}"
PORT="${NAPCAT_PLUS_PORT:-6099}"
BIND="${NAPCAT_PLUS_BIND:-0.0.0.0}"

say() { printf '%s\n' "$*"; }
fail() { printf '错误: %s\n' "$*" >&2; exit 1; }

# Verify pinned official releases before starting a container. Custom images and
# non-version tags retain their existing behavior.
verify_image_version() {
  local ref="$1" tag_version actual
  [[ "$ref" == ghcr.io/ljy2231/napcat-plus:* ]] || return 0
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

say "=== Napcat-Plus 一键安装 ==="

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
if [[ "$DIR" == /opt/napcat-plus && ( -f /etc/napcat-docker-updater/policy.json || -d /var/lib/napcat-updater-setup ) ]]; then
  fail "此安装已由网页更新器接管或有未完成的启用记录；请使用网页更新，不要用安装器覆盖 Compose。"
fi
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
    [[ "$IMAGE" =~ ^ghcr\.io/ljy2231/napcat-plus:v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || fail '镜像站仅支持官方 vX.Y.Z 镜像；自定义镜像请使用 NAPCAT_PLUS_MIRROR=direct。'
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
name: napcat-plus
services:
  napcat:
    image: ${IMAGE}
    container_name: napcat-plus
    hostname: napcat-plus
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
  say "✅ Napcat-Plus 已启动"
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
say "网页在线更新需要在 Linux 宿主机首次启用：参阅 deploy/docker-updater/README.md（0.5.3）。"
say "启用脚本：https://raw.githubusercontent.com/ljy2231/Napcat-Plus/v0.5.3/deploy/enable-updates.sh"
