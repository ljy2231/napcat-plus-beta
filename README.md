# Napcat-Plus Beta

基于 NapCatQQ 的自托管 QQ 机器人增强控制台，提供登录诊断、内置 GSCore 连接管理、插件管理和中文 WebUI。

> 非腾讯官方产品，与 NapCat 原作者无隶属关系。目前处于测试阶段，可能存在 BUG；请遵守平台规则，不得用于骚扰、垃圾消息或未经授权的账号操作。

## 安装

需要 Linux amd64、Docker 和 Docker Compose，以及 Docker 和安装目录的写入权限（通常使用 root）。

```bash
curl -fsSL https://raw.githubusercontent.com/ljy2231/napcat-plus-beta/main/deploy/install.sh | bash
```

脚本会拉取 `ghcr.io/ljy2231/napcat-plus-beta:v0.6.1`、生成 WebUI Token 并启动容器，最后打印访问地址和 Token。默认端口 `6100`，数据保存在 `/opt/napcat-plus-beta` 下的 `qq/`、`config/`、`plugins/`。

默认直连官方 GHCR。生成或沿用 Token 后，交互终端会询问「是否使用镜像站拉取（y/N）」；选择 `y` 后检测候选站，列出可用状态和耗时，再输入序号选择，`0` 使用官方直连。通过 `curl | bash` 安装时从 `/dev/tty` 读取选择，不读取管道中的脚本内容；没有交互终端时默认直连。

候选站包括 `https://hub.002230.xyz:50000/`、`https://hub.mcydc.xyz/`、[南京大学 GHCR 镜像](https://doc.nju.edu.cn/books/e1654/page/ghcr) 和 `https://ghcr.dockerproxy.net/`。四个站点均使用 HTTPS。脚本每次检测目标镜像清单与官方摘要是否一致，不保证完整下载速度。选择镜像站需要 Python 3，并仍需直连官方 GHCR 获取可信摘要。脚本不修改全机 Docker 配置、不向镜像站发送账号 Token。自定义非官方镜像请使用 `NAPCAT_PLUS_MIRROR=direct`。不要将 WebUI 无保护地暴露到公网。

可通过环境变量调整安装配置：

| 变量 | 默认值 | 用途 |
| --- | --- | --- |
| `NAPCAT_PLUS_PORT` | `6100` | 宿主端口 |
| `NAPCAT_PLUS_DIR` | `/opt/napcat-plus-beta` | 安装及数据目录 |
| `NAPCAT_PLUS_BIND` | `0.0.0.0` | 监听地址，反向代理后可设为 `127.0.0.1` |
| `NAPCAT_PLUS_IMAGE` | `ghcr.io/ljy2231/napcat-plus-beta:v0.6.1` | 指定容器镜像和版本 |
| `NAPCAT_PLUS_MIRROR` | 交互询问，无终端时直连 | `direct` 或列表中候选站的完整 URL，用于无人值守安装 |

Beta 的 Compose 项目名和容器名均为 `napcat-plus-beta`。请勿与正式版共用数据目录或启用正式版宿主更新器。重复安装会保留数据和 Token，但会重写 Compose 文件，覆盖手动修改的 Compose 配置。

## 使用与更新

- **登录 QQ**：打开安装完成后显示的 WebUI 地址，使用 Token 进入控制台。
- **连接 GSCore**：将服务加入同一 Docker 网络，填写 `ws://<GSCore服务名>:8765`。QQ 登录后检查连接状态；启用内置连接前停用旧桥接插件，避免重复收发。GSCore 需自行部署，仅连接可信实例，公网使用 `wss://` 和 Token。
- **升级**：先停止实例并备份三个数据目录，再指定目标版本重新安装：

```bash
NAPCAT_PLUS_IMAGE='ghcr.io/ljy2231/napcat-plus-beta:<目标版本标签>' \
  bash -c "$(curl -fsSL https://raw.githubusercontent.com/ljy2231/napcat-plus-beta/main/deploy/install.sh)"
```

固定版本不会随 `docker compose pull` 自动切换版本号。不要让新旧实例同时使用同一 QQ 数据；回滚前停止新实例，并确认数据格式兼容。默认禁用上游在线更新，避免覆盖本项目功能。

停止并删除默认安装的容器（保留数据）：

```bash
docker compose -f /opt/napcat-plus-beta/compose.yaml down
```

自定义安装目录时请调整路径。彻底卸载前先备份，再自行删除数据目录；不要使用全局 Docker 清理命令。

## 从源码部署与开发

源码部署：

```bash
cp deploy/.env.example deploy/.env
# 编辑 deploy/.env，将 WEBUI_TOKEN 改为随机强密码
mkdir -p /opt/napcat-plus/{qq,config,plugins}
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

QQ 侧状态显示默认开启，QQ 登录后在任意群聊或私聊发送 `#napcat` 即可收到状态回复。默认仅展示标题 `Napcat-Plus`、CPU 使用率和内存使用率；可在 **系统配置 → 状态显示** 关闭或自定义，已有配置保留。不依赖 GSCore，也不需要安装插件。

- 可自定义唤醒词、回复标题，以及 CPU 型号/逻辑核心数、内存占用/总量、数据所在文件系统的硬盘占用/总容量、网络上下行速率、公网 IP 等展示项。
- 唤醒词按完整纯文本匹配（忽略首尾空格），不匹配普通消息中的关键词；有防刷限制。
- 公网 IP 默认不查询、不展示。开启后通过外部 HTTPS 服务获取服务器出口 IP，默认隐藏 IPv4 后两段或 IPv6 后半部分；关闭掩码会向所有触发者公开完整 IP。
- 「获取实时预览」使用当前未保存表单，不保存配置、不发送 QQ 消息。保存配置立即生效。
- Docker 内统计受容器可见资源和文件系统影响，不保证等于宿主机总资源；网络速率不是带宽上限。磁盘容量不是所有物理硬盘之和。

## 代理设置

系统配置 → 代理设置中可分别选择 GitHub 和 Docker 的「空（直连）」「使用内置代理」「自定义」。默认直连；保存立即应用，测试连接仅测试草稿、不保存。

- GitHub URL 前缀用于控制台正式版本检查，例如 `https://hub.002230.xyz:50000/https://api.github.com/repos/ljy2231/Napcat-Plus/releases/latest`。
- Docker 为 HubProxy 兼容的 registry 服务地址，例如 `https://hub.002230.xyz:50000/`，用于宿主网页更新器下载镜像，不修改全机 Docker daemon。首次仍需启用宿主更新器，安装代理设置页面不会自动授予宿主权限。
- 当前源码的内置代理使用 HTTPS。已发布的 v0.5.6 镜像仍使用旧地址，可选择「自定义」填写上述 HTTPS 地址。
- 第三方代理可看到请求内容，应用不向代理发送账号 Token。自定义 HTTP 代理不加密传输，流量可能被查看或篡改。Docker 下载仍需直连官方 GHCR 核验摘要；失败时不会自动回退。
- 配置文件为数据配置目录中的 `console-proxy.json`。已有宿主更新服务需同步升级更新器程序，单独替换应用镜像不会更新宿主程序。

## 说明与许可

- 保留二维码、快捷登录、密码与验证流程，以及 OneBot、聊天、文件和插件功能。
- 内置 GSCore 适配器不保证覆盖旧插件全部扩展，切换前请用测试账号验证。
- 原生 QQ 环境、账号风控及平台变化可能影响可用性，单元测试不能替代真实环境验证。
- 详细改造和测试边界见 [改造说明](docs/console-changes.md)；问题反馈请到 [Issues](https://github.com/ljy2231/Napcat-Plus/issues)，并隐去账号、Token 和二维码等敏感信息。
- 基线为 [ljy2231/NapCatQQ@72912f2](https://github.com/ljy2231/NapCatQQ/commit/72912f293924f43463b5976b01fc094a8ae11481)，原项目为 [NapNeko/NapCatQQ](https://github.com/NapNeko/NapCatQQ)，Copyright © 2024 Mlikiowa。
- Napcat-Plus Beta 采用 [MIT 许可证](LICENSE)。使用、修改或分发本项目时，请保留版权声明和许可文本。
- 本许可不改变上游原项目的许可。QQ 客户端、第三方依赖及带有独立许可证的组件仍适用各自的许可条款。
- 本项目部分代码由 AI 编写。
