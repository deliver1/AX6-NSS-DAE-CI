#!/bin/bash
set -e

PKG_PATH="$GITHUB_WORKSPACE/$WRT_DIR/package"
WRT_ROOT="$GITHUB_WORKSPACE/$WRT_DIR"

# 1. 美化 argon 主题默认配色
if [ -f "$PKG_PATH/luci-theme-argon/luci-app-argon-config/root/etc/config/argon" ]; then
	sed -i "s/primary '.*'/primary '#31a1a1'/; s/'0.2'/'0.5'/; s/'none'/'bing'/; s/'600'/'normal'/" \
		"$PKG_PATH/luci-theme-argon/luci-app-argon-config/root/etc/config/argon"
	echo "theme-argon configured"
fi

# 2. 修复 Rust 编译选项（如有依赖）
RUST_FILE="$(find "$WRT_ROOT/feeds/packages" -maxdepth 3 -type f -wholename '*/rust/Makefile' -print -quit 2>/dev/null || true)"
if [ -n "$RUST_FILE" ] && [ -f "$RUST_FILE" ]; then
	sed -i 's/ci-llvm=true/ci-llvm=false/g' "$RUST_FILE"
	echo "rust Makefile fixed"
fi

# 3. 写入经过实测验证的 Redmi AX6 均衡网络 sysctl（无 256KB 限速、禁 TFO、稳长连接、PPPoE PMTU）
echo ">>> Installing optimized AX6 sysctl..."
BASE_FILES_DIR="$WRT_ROOT/package/base-files/files"
mkdir -p "$BASE_FILES_DIR/etc/sysctl.d"
cat > "$BASE_FILES_DIR/etc/sysctl.d/99-ax6-optimize.conf" << 'SYSCTLEOF'
# Redmi AX6 (512MB RAM / PPPoE 1492 / QCA NSS + dae eBPF) 实测均衡调优
net.netfilter.nf_conntrack_max=65536
net.netfilter.nf_conntrack_tcp_timeout_established=3600
net.netfilter.nf_conntrack_tcp_timeout_time_wait=30
net.netfilter.nf_conntrack_udp_timeout=30
net.netfilter.nf_conntrack_udp_timeout_stream=120

# 关闭 TCP Fast Open，避免国内移动 PPPoE / CDN 建连卡死
net.ipv4.tcp_fastopen=0

# PPPoE MTU 1492 PMTU 黑洞自动探测
net.ipv4.tcp_mtu_probing=1

# 均衡 Socket 缓冲（4MB 上限 / 64KB 默认，既不限速海外高延迟单线程也不膨胀内存）
net.core.rmem_max=4194304
net.core.wmem_max=4194304
net.core.rmem_default=65536
net.core.wmem_default=65536
net.ipv4.tcp_rmem=4096 131072 4194304
net.ipv4.tcp_wmem=4096 65536 4194304
net.core.netdev_max_backlog=2048
SYSCTLEOF

# 4. 复制镜像覆盖层（bpffs 开机挂载 + @daeuniverse 官方 apk 源与公钥 + WAN 重连重载脚本）
echo ">>> Installing overlay files/etc..."
if [ -d "$GITHUB_WORKSPACE/files/etc" ]; then
	mkdir -p "$WRT_ROOT/files"
	cp -a "$GITHUB_WORKSPACE/files/etc" "$WRT_ROOT/files/"
	[ -f "$WRT_ROOT/files/etc/init.d/bpffs" ] && chmod +x "$WRT_ROOT/files/etc/init.d/bpffs"
	[ -f "$WRT_ROOT/files/etc/hotplug.d/iface/99-dae-wan" ] && chmod +x "$WRT_ROOT/files/etc/hotplug.d/iface/99-dae-wan"

	mkdir -p "$WRT_ROOT/files/etc/rc.d"
	if [ -f "$WRT_ROOT/files/etc/init.d/bpffs" ]; then
		ln -sf ../init.d/bpffs "$WRT_ROOT/files/etc/rc.d/S10bpffs"
		ln -sf ../init.d/bpffs "$WRT_ROOT/files/etc/rc.d/K90bpffs"
	fi
	find "$WRT_ROOT/files/etc" -type f | sed 's/^/  overlay: /'
fi

# 5. 将 QCA NSS 源码地址从不稳定的 git.codelinaro.org 切换到 GitHub 镜像（commit 与 SHA256 完全一致）
echo ">>> Switching package/qca-nss PKG_SOURCE_URL to CodeLinaro-mirror on GitHub..."
if [ -d "$WRT_ROOT/package/qca-nss" ]; then
	find "$WRT_ROOT/package/qca-nss" -name Makefile -type f -exec sed -i \
		's|PKG_SOURCE_URL:=https://git.codelinaro.org/clo/qsdk/oss/lklm/|PKG_SOURCE_URL:=https://github.com/CodeLinaro-mirror/qsdk_oss_lklm_|g' {} +
	grep -rn "CodeLinaro-mirror" "$WRT_ROOT/package/qca-nss" || true
fi

echo ">>> Handles.sh done"
