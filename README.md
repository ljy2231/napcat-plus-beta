# Napcat-Plus Beta

基于 NapCatQQ 的自托管 QQ 机器人增强控制台，提供登录诊断、内置 GSCore 连接管理、插件管理和中文 WebUI。

> 非腾讯官方产品，与 NapCat 原作者无隶属关系。目前处于测试阶段，可能存在 BUG；请遵守平台规则，不得用于骚扰、垃圾消息或未经授权的账号操作。

## 安装

新装默认启用 Beta 网页更新器，需要 Linux amd64、root、systemd、Python 3、标准 rootful Docker 和 Compose 插件 ≥ 2.20.0。**已安装 Beta v0.6.1 或更高版本？可按[网页更新器](#网页更新器)补装或直接使用网页更新。**

```bash
curl -fsSL https://raw.githubusercontent.com/ljy2231/napcat-plus-beta/main/deploy/install.sh | sudo bash
```

脚本会拉取 `ghcr.io/ljy2231/napcat-plus-beta:v0.6.4`、生成 WebUI Token 并启动容器，最后打印访问地址和 Token。交互安装提示 `请设置端口:(默认6100)`，回车或无终端时默认使用 `6100`；也可以提前设置 `NAPCAT_PLUS_PORT`。默认同时监听 `0.0.0.0:6100` 和 `[::]:6100`，容器内仍为 `6099`。请限制 IPv4 和 IPv6 防火墙的访问来源。数据保存在 `/opt/napcat-plus-beta` 下的 `qq/`、`config/`、`plugins/`。

默认直连官方 GHCR。检测到已有 `.env`、`qq`、`config` 或 `plugins` 时，交互终端会先询问「检测到已有配置，是否保留现有配置文件？（Y/n）」，默认保留。输入 `n` 后还须在「确定要重置所有配置吗？当前操作无法回滚！ (N/y)」明确输入 `y` 才会执行「清空配置文件...」：清空 Beta 专属 `.env`、应用配置、QQ 登录数据和插件，重新生成 Token，旧数据保存在私有 `.reset-backup-*` 备份目录。受管部署的重置还会校验更新器基线、容器身份和已提交镜像，保留端口、宿主更新器、systemd 单元及更新策略；数据清空后自动通过已保留的宿主更新器升级到当前安装脚本目标版本（本版为 v0.6.4），并保留更新后的基线。非交互或默认回车不会清空。若选择保留配置（输入 `Y` 或直接回车），安装脚本会保留现有 Token、QQ 数据、配置、插件和端口，刷新宿主更新器程序后直接由脚本触发升级到目标版本，不再要求你前往 WebUI。之后询问「是否使用镜像站拉取（y/N）:」；选择 `y` 后检测候选站，列出可用状态和耗时，再输入序号选择，`0` 使用官方直连。通过 `curl | bash` 安装时从 `/dev/tty` 读取选择，不读取管道中的脚本内容；没有交互终端时默认直连。

候选站包括 `https://hub.002230.xyz:50000/`、`https://hub.mcydc.xyz/`、[南京大学 GHCR 镜像](https://doc.nju.edu.cn/books/e1654/page/ghcr) 和 `https://ghcr.dockerproxy.net/`。四个站点均使用 HTTPS。脚本每次检测目标镜像清单与官方摘要是否一致，不保证完整下载速度。选择镜像站需要 Python 3，并仍需直连官方 GHCR 获取可信摘要。脚本不修改全机 Docker 配置、不向镜像站发送账号 Token。自定义非官方镜像请使用 `NAPCAT_PLUS_MIRROR=direct`。不要将 WebUI 无保护地暴露到公网。

启用更新器会在容器健康后备份数据并短暂重建一次，允许网页请求更新到本 Beta 仓库的已发布版本。容器只挂载受限更新接口，不挂载 Docker socket。如需跳过，在管道右侧使用 `sudo env NAPCAT_PLUS_UPDATER=off bash`。自定义目录或第三方镜像不自动启用。请检查安装末尾的实际启用结果。

反向代理、公网 NAT 或多网卡时，请显式指定浏览器地址，例如将管道右侧换成 `sudo env NAPCAT_PLUS_ORIGIN=https://qq.example.com bash`。可通过环境变量调整安装配置：

| 变量 | 默认值 | 用途 |
| --- | --- | --- |
| `NAPCAT_PLUS_PORT` | `6100` | 宿主端口 |
| `NAPCAT_PLUS_DIR` | `/opt/napcat-plus-beta` | 安装及数据目录 |
| `NAPCAT_PLUS_BIND` | IPv4 + IPv6 全地址 | 显式设置时仅绑定指定地址；本机反向代理可设 `127.0.0.1` |
| `NAPCAT_PLUS_IMAGE` | `ghcr.io/ljy2231/napcat-plus-beta:v0.6.4` | 指定容器镜像和版本 |
| `NAPCAT_PLUS_MIRROR` | 交互询问，无终端时直连 | `direct` 或列表中候选站的完整 URL，用于无人值守安装 |
| `NAPCAT_PLUS_UPDATER` | `auto` | 自动启用或指定 `off` 跳过 |
| `NAPCAT_PLUS_ORIGIN` | 本机 IP 和宿主端口组成的 HTTP 地址 | 必须匹配浏览器来源，不含 `/webui/` 等路径 |

Beta 的 Compose 项目名和容器名均为 `napcat-plus-beta`。请勿与正式版共用数据目录或启用正式版宿主更新器。已受管或有启用记录时，安装器会停止，避免覆盖配置。

## 终端控制台

默认目录新装后，在 Docker 宿主机输入 `napcat-plus`（权限不足时用 `sudo napcat-plus`）。菜单仅管理 `napcat-plus-beta`，可查看运行状态、端口、最近日志和网页更新器状态，启动、停止、重启或设置双栈端口。

**已安装的 Beta 无需重装。** 仅补装终端命令（需要 Python 3 和 root），不会重启容器或改动现有端口：

```bash
curl -fsSL https://raw.githubusercontent.com/ljy2231/napcat-plus-beta/main/deploy/install.sh | sudo bash -s -- --console-only
sudo napcat-plus
```

已启用网页更新器且当前绑定 `0.0.0.0` 的旧版用户，可选 **7**，按回车使用 6100 或输入其他端口，再确认切换双栈。容器会短暂重建，保留原镜像和数据。不会自动扩大仅本机或指定 IP 的监听范围。双栈需宿主及 Docker 支持 IPv6 端口发布；不会修改全局 Docker 网络配置。

## 网页更新器

**已有 Beta v0.6.1：** 保持原容器运行且健康。仅适用于默认目录的一键安装。先备份重要数据，把下面的 `ORIGIN` 换成浏览器实际使用的协议、主机和端口（不含路径），再在 Docker 宿主机上执行。首次只读预检，不会重建容器：

```bash
ORIGIN='http://192.168.1.10:6100'
sudo curl -fsSL https://raw.githubusercontent.com/ljy2231/napcat-plus-beta/main/deploy/enable-updates.sh -o /root/enable-napcat-beta-updates.sh &&
  sudo bash /root/enable-napcat-beta-updates.sh --origin "$ORIGIN"
```

预检通过后在同一终端执行：

```bash
sudo bash /root/enable-napcat-beta-updates.sh --origin "$ORIGIN" --apply --accept-official-releases
```

执行即授权宿主信任本 Beta 仓库的正式 Release 和对应 GHCR 摘要。补装本身不改变当前应用版本，保留 Token、端口、QQ 数据、配置和插件。看到启用成功后刷新「关于与版本 → Napcat-Plus Beta 版本检查」，点击「更新」并确认弹窗。弹窗会显示当前 Docker 代理方式，例如「确定使用内置代理进行更新到 V0.6.4 吗？」；确认后由宿主重新核验版本和官方摘要。v0.6.4 的「更新」按钮会先做宿主预检；若预检发现版本已是最新或代理设置变化，会拒绝提交并提示刷新。也可在上面的启用命令末尾加 `--upgrade` 请求首次更新。

失败时不要删除启用记录或反复运行脚本；检查 `sudo systemctl status napcat-plus-beta-updater.socket` 与 `/var/lib/napcat-plus-beta-updater-setup/` 下的启用日志。2FA、特殊 Docker 环境、反向代理和恢复方法见[宿主更新器说明](deploy/docker-updater/README.md)。

## 使用与更新

- **登录 QQ**：打开安装完成后显示的 WebUI 地址，使用 Token 进入控制台。
- **连接 GSCore**：将服务加入同一 Docker 网络，填写 `ws://<GSCore服务名>:8765`。QQ 登录后检查连接状态；启用内置连接前停用旧桥接插件，避免重复收发。GSCore 需自行部署，仅连接可信实例，公网使用 `wss://` 和 Token。
- **已启用更新器**：可在版本检查区点击「更新」并确认弹窗（会注明直连、内置代理或自定义代理）；也可以重新运行安装脚本并选择保留配置（`Y`/回车），由脚本刷新宿主更新器并完成升级。选择 `n → y` 则先完整重置再升级。不要同时重复提交更新。
- **未受管的手动升级**：先停止实例并备份三个数据目录，再指定目标版本和原有安装参数重新安装：

```bash
NAPCAT_PLUS_UPDATER=off NAPCAT_PLUS_IMAGE='ghcr.io/ljy2231/napcat-plus-beta:<目标版本标签>' \
  bash -c "$(curl -fsSL https://raw.githubusercontent.com/ljy2231/napcat-plus-beta/main/deploy/install.sh)"
```

固定版本不会随 `docker compose pull` 自动切换版本号。不要让新旧实例同时使用同一 QQ 数据；回滚前停止新实例，并确认数据格式兼容。默认禁用上游在线更新，避免覆盖本项目功能。

停止并删除默认安装的容器（保留数据）：

```bash
docker compose -f /opt/napcat-plus-beta/compose.yaml down
```

自定义安装目录时请调整路径。彻底卸载前先备份，再自行删除数据目录；不要使用全局 Docker 清理命令。

## 从源码部署与开发

源码部署使用独立的开发目录和项目名称，不自动启用宿主更新器：

```bash
cp deploy/.env.example deploy/.env
# 编辑 deploy/.env，将 WEBUI_TOKEN 改为随机强密码
mkdir -p /opt/napcat-plus-beta-dev/{qq,config,plugins}
docker compose --env-file deploy/.env -f deploy/compose.yaml up -d --build
```

修改安装目录后，须提前创建对应数据子目录。不要同时启动源码部署与一键安装实例占用相同端口。

本地开发需要 Node.js 24 和 pnpm 9.15.9：

```bash
corepack enable
pnpm install --frozen-lockfile --ignore-scripts
pnpm run typecheck
pnpm --filter napcat-test exec vitest run
pnpm run build:webui
pnpm run build:shell
```

## QQ 状态显示

QQ 侧状态显示默认开启，QQ 登录后在任意群聊或私聊发送 `#napcat` 即可收到状态回复。默认仅展示标题 `Napcat-Plus-Beta V0.6.4`（随运行版本自动更新）、CPU 使用率和内存使用率；可在 **系统配置 → 状态显示** 关闭或自定义，已有配置保留。不依赖 GSCore，也不需要安装插件。

- 可自定义唤醒词、回复标题，以及 CPU 型号/逻辑核心数、内存占用/总量、数据所在文件系统的硬盘占用/总容量、网络上下行速率、公网 IP 等展示项。
- 唤醒词按完整纯文本匹配（忽略首尾空格），不匹配普通消息中的关键词；有防刷限制。
- 公网 IP 默认不查询、不展示。开启后从 IPIP 查询出口 IP 和国家（失败尝试 IP.SB），只显示国家，如 `IP 地址 123.45.***.*** (中国)`，不显示省市和运营商。成功结果缓存 5 分钟，默认隐藏 IPv4 后两段或 IPv6 后半部分；关闭掩码会向所有触发者公开完整 IP。
- 「获取实时预览」使用当前未保存表单，不保存配置、不发送 QQ 消息。保存配置立即生效。
- Docker 内统计受容器可见资源和文件系统影响，不保证等于宿主机总资源；网络速率不是带宽上限。磁盘容量不是所有物理硬盘之和。

## 代理设置

系统配置 → 代理设置中可分别选择 GitHub 和 Docker 的「空（直连）」「使用内置代理」「自定义」。默认直连；保存立即应用，测试连接仅测试草稿、不保存。

- GitHub URL 前缀用于控制台正式版本检查，例如 `https://hub.002230.xyz:50000/https://api.github.com/repos/ljy2231/napcat-plus-beta/releases/latest`。
- Docker 为 HubProxy 兼容的 registry 服务地址，例如 `https://hub.002230.xyz:50000/`，用于宿主网页更新器下载镜像，不修改全机 Docker daemon。首次仍需启用宿主更新器，安装代理设置页面不会自动授予宿主权限。
- 内置代理使用 HTTPS。
- 第三方代理可看到请求内容，应用不向代理发送账号 Token。自定义 HTTP 代理不加密传输，流量可能被查看或篡改。Docker 下载仍需直连官方 GHCR 核验摘要；失败时不会自动回退。
- 配置文件为数据配置目录中的 `console-proxy.json`。已有宿主更新服务需同步升级更新器程序，单独替换应用镜像不会更新宿主程序。

## 说明与许可

- 保留二维码、快捷登录、密码与验证流程，以及 OneBot、聊天、文件和插件功能。
- 内置 GSCore 适配器不保证覆盖旧插件全部扩展，切换前请用测试账号验证。
- 原生 QQ 环境、账号风控及平台变化可能影响可用性，单元测试不能替代真实环境验证。
- 详细改造和测试边界见 [改造说明](docs/console-changes.md)；问题反馈请到 [Issues](https://github.com/ljy2231/napcat-plus-beta/issues)，并隐去账号、Token 和二维码等敏感信息。
- 基线为 [ljy2231/NapCatQQ@72912f2](https://github.com/ljy2231/NapCatQQ/commit/72912f293924f43463b5976b01fc094a8ae11481)，原项目为 [NapNeko/NapCatQQ](https://github.com/NapNeko/NapCatQQ)，Copyright © 2024 Mlikiowa。
- Napcat-Plus Beta 采用 [MIT 许可证](LICENSE)。使用、修改或分发本项目时，请保留版权声明和许可文本。
- 本许可不改变上游原项目的许可。QQ 客户端、第三方依赖及带有独立许可证的组件仍适用各自的许可条款。
- 本项目部分代码由 AI 编写。
