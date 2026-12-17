# AX6-NSS-DAE-CI

专为 **Redmi AX6（原厂分区 `redmi_ax6-stock`）** 定制的轻量化 **纯有线主路由** ImmortalWrt 云编译仓库。

## 特性亮点
- **上游源码**：`VIKINGYFY/immortalwrt`（`main` 分支，**Linux 6.18 LTS** 内核 + 满血高通 **NSS FW 12.5 + ECM** 硬件加速）
- **无 Wi-Fi 极致精简**：完整剔除 Wi-Fi（收回 Q6 预留内存）、USB、外接文件系统（ext4/f2fs/ntfs/automount）与废弃隧道驱动，留足内存给代理与转发
- **开箱即用 `dae 2.1.3` 稳定版**：基于官方 `daeuniverse/openwrt-packages` 源码直接编译预装 `dae 2.1.3` + `luci-app-dae` + `luci-lib-daeuniverse`（含中文）+ `vmlinux-btf-builtin` + `v2ray-geoip/geosite` + 自动规则更新器
- **未来平滑扩展**：内置 `@daeuniverse` 官方 apk 签名源与 `/sys/fs/bpf` 开机自动挂载，日后一键升级或切回正式版 `honk`
- **无坑默认调优**：
  - 彻底移除与 NSS/eBPF 冲突的 `kmod-nft-fullcone` 与软件 Flow Offload
  - 内置均衡版 `/etc/sysctl.d/99-ax6-optimize.conf`（`conntrack 65536`、`established 3600s`、`tcp_fastopen=0`、`tcp_mtu_probing=1`、`4MB/64KB` Socket 缓冲，不限速且稳长连接）
  - 内置 WAN 重连热插拔重载脚本 `/etc/hotplug.d/iface/99-dae-wan`
  - 修复南大软件源镜像拼写（`mirrors.nju.edu.cn/immortalwrt`）与每周 geo 规则热重载

## 默认信息
- **后台地址**：`192.168.10.1`
- **主机名**：`AX6-OWRT`
- **默认主题**：`argon`
- **登录密码**：无（首次登录后请自行设置）

## 手动触发编译
进入仓库 **Actions -> `AX6-6.18-DAE-NOWIFI` -> Run workflow** 即可触发云编译，完成后固件自动发布到 **Releases**。
