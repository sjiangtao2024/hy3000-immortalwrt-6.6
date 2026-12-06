# Philips HY3000 ImmortalWrt 24.10 (Linux 6.6) 云编译与备份工程

基于 `padavanonly/immortalwrt-mt798x-6.6`（`openwrt-24.10-6.6` 分支），为 **Philips HY3000（MT7981B + 1GB RAM + 128GB eMMC）** 定制精简固件：

- **内核与驱动**：Linux 6.6 主线内核 + 联发科闭源 Wi-Fi 驱动（`mt_wifi` + `mtwifi-cfg` + `WHNAT/WED` + `kmod-mediatek_hnat`）
- **预装组件**：PassWall（Xray + ChinaDNS-NG + Geoview）、`dnsmasq-full`（完整支持 `nftset` + `ipset`）、Tailscale、FRP (`frpc`)、ttyd、eMMC 分区/文件系统工具
- **默认配置**：后台地址 `192.168.50.1`，时区 `Asia/Shanghai`

> **安全提示**：本地路由器备份存放在 `backup/` 目录，已在 `.gitignore` 中严格排除，**绝对不要**将 `backup/` 提交或推送到 GitHub。

---

## 一、为什么推荐 GitHub Actions 而不是 macOS 本地直接编译？

- **macOS 原生不能直接编译 OpenWrt**：macOS 默认 APFS 为大小写不敏感文件系统，OpenWrt/ImmortalWrt 源码编译强依赖大小写敏感的 Linux 文件系统及 GNU 工具链。
- **Mac mini 本地若要编译**：需要安装 Docker Desktop / OrbStack / Lima，创建一个**大小写敏感的 Linux 容器**并挂入 Linux 卷再编译；虽有 12 核 / 48GB 内存，但仍需拉取十几 GB 源码与交叉工具链。
- **GitHub Actions 云编译**：无需在本地装 Docker，干净的 Ubuntu 22.04 环境约 25~35 分钟自动编完，并直接生成 Release 下载链接。

---

## 二、如何推送到 GitHub 并触发编译

本机 `gh` CLI 已登录账号 `sjiangtao2024`，在当前目录执行以下两步即可（建议建为 **Private 私有仓库**）：

```bash
# 1. 创建私有仓库并推送代码
gh repo create hy3000-immortalwrt-6.6 --private --source=. --remote=origin --push

# 2. 手动触发云编译工作流
gh workflow run build-hy3000.yml
```

查看编译进度：

```bash
gh run watch
```

编译完成后，可在 GitHub 仓库的 **Releases** 或 **Actions Artifacts** 中下载 `immortalwrt-mediatek-filogic-philips_hy3000-squashfs-sysupgrade.bin`。

---

## 三、安全刷机与恢复清单

1. **确认刷机前备份完好**：核对 `backup/20261206/mmcblk0p2_factory.bin`（2MB 无线校准）和 `mmcblk0p3_fip.bin`（2MB U-Boot）。
2. **刷入新固件**：用网线直连电脑，在 LuCI `系统 -> 备份/升级` 中上传 `*-squashfs-sysupgrade.bin`，**务必取消勾选“保留当前配置”**（跨 5.4 -> 6.6 内核不可保留旧配置）。
3. **刷机后恢复**：
   - 登录后默认后台 `http://192.168.50.1`（无密码）；
   - 设置 Wi-Fi（5G 信道 149 / HE80，2.4G 信道 6 / HE20）；
   - 挂载 `/dev/mmcblk0p7` 到 `/mnt/data`；
   - 按 `backup/20261206/configs/` 中的备份恢复 PassWall 节点、Tailscale 状态（`/etc/tailscale/tailscaled.state`）和 `frpc.ini`。
