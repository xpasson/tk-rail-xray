# Crane Cloud 乌干达节点 — tk-rail-xray

VLESS + WebSocket 节点镜像源码，跑在 Crane Cloud（cranecloud.io）上。
入站：VLESS，端口 8080，`network: ws`，路径 `/tk-rail`，`security: none`；
出站：freedom；日志写 stdout。

## 安全红线

- **UUID 不进镜像**：`Dockerfile` 里没有任何 UUID，也没有 `ENV UUID=...` 默认值。
  容器启动时 `entrypoint.sh` 从环境变量 `$UUID` 读取，缺失就报错退出。
- 真实 UUID 只放在两处：Crane Cloud 部署时的环境变量，以及主代理手里的
  订阅链接（域名拿到之后才生成）。不要写进 git、不要提交到公开仓库、
  不要出现在任何公开文件里。
- 本地参考用 `.env.example`（占位 UUID `00000000-0000-0000-0000-000000000000`），
  真实 `.env` 已被 `.gitignore` 排除。

## 文件

| 文件 | 说明 |
| --- | --- |
| `Dockerfile` | alpine 基础，装 curl/ca-certificates，下载 Xray v26.11.9（2026-12-04 查 GitHub Releases 确认的最新稳定版），解压到 `/usr/local/bin/xray` |
| `entrypoint.sh` | 启动时读 `$UUID`（必填）、`$PORT`（默认 8080）、`$WS_PATH`（默认 `/tk-rail`），生成 `/etc/xray/config.json`，先 `xray -test` 校验，通过才 `exec xray run` |
| `.env.example` | 环境变量占位说明（无真实 UUID） |
| `.github/workflows/build-push.yml` | GitHub Actions 构建推送草稿 |
| `.dockerignore` | `README.md`、`.github`、`.env` 等不进镜像 |

## 本地无 Docker，构建走 GitHub Actions

本机没有 Docker（`docker` 命令不存在），所以**不做本地 `docker build`**，
构建和推送全部走 GitHub Actions：

1. 把本目录推到一个 GitHub 仓库（公开），分支 `main`。
2. 构建和推送全部走 GitHub Actions，不需要任何外部账号或 Token：
   推送到 `main` 即触发 `.github/workflows/build-push.yml`，
   用 Actions 自带的 `GITHUB_TOKEN` 登录 `ghcr.io`，Buildx 构建
   `linux/amd64`，推送到 `ghcr.io/xpasson/tk-rail-xray:latest`。
3. 去 Actions 页确认构建成功、ghcr.io 上出现 `tk-rail-xray:latest`。

## 在 Crane Cloud 部署

1. cranecloud.io 注册（邮箱注册，免卡；激活链接必须用浏览器点开，
   程序抓取会 404）。
2. 新建应用，选 Docker 镜像部署，镜像名填
   `ghcr.io/xpasson/tk-rail-xray:latest`。
3. 环境变量：
   - `UUID` = 你的 UUID（必填）
   - `PORT` = `8080`（Crane 默认也可能是 8080，按平台提示填）
   - `WS_PATH` = `/tk-rail`
4. 部署成功后拿到域名，形如 `<app>.renu-01.cranecloud.io`。
5. 自检：真实客户端连上返回 204，出口 IP 是乌干达坎帕拉。
6. 订阅链接（vless、443、TLS、ws 路径 `/tk-rail`）和二维码等域名拿到后再发。

## 本地校验记录（2026-12-04）

- Xray 版本：v26.11.9（`Xray-linux-64.zip`，GitHub Releases 最新稳定版）
- 校验方式：本机下载二进制到 `/tmp`，用真实 UUID 生成 config，
  跑 `xray -test -config /etc/xray/config.json`。
- 结果：`xray -test -config /etc/xray/config.json` 输出 `Configuration OK`，
  退出码 0；另用 `timeout` 跑完整 `entrypoint.sh`，校验通过后 Xray 正常启动监听。

## 后续还缺什么

- [ ] 推送到 GitHub → Actions 构建成功 → ghcr.io 出现镜像
- [ ] Crane 上部署拿到 `.renu-01.cranecloud.io` 域名
- [ ] 真实客户端自检（204、出口 IP 乌干达坎帕拉）后，再发订阅链接和二维码
