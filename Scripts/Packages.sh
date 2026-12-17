#!/bin/bash
set -e

# 当前工作目录为 ./wrt/package/

# 1. 移除官方 feed 中可能冲突的旧版 dae / v2ray-geodata / argon
rm -rf ../feeds/luci/applications/luci-app-dae*
rm -rf ../feeds/luci/themes/luci-theme-argon*
rm -rf ../feeds/packages/net/{v2ray-geodata,dae*}

# 2. 克隆 argon 主题（兼容 OpenWrt 25.12 / 6.18）
echo ">>> Cloning sbwml/luci-theme-argon (openwrt-25.12)..."
git clone --depth=1 --single-branch --branch openwrt-25.12 https://github.com/sbwml/luci-theme-argon.git luci-theme-argon

# 3. 克隆官方 daeuniverse/openwrt-packages，提取 dae / luci-app-dae / luci-lib-daeuniverse / vmlinux-btf-builtin
echo ">>> Cloning official daeuniverse/openwrt-packages..."
git clone --depth=1 --single-branch --branch main https://github.com/daeuniverse/openwrt-packages.git /tmp/daeuniverse-openwrt-packages
for pkg in dae luci-app-dae luci-lib-daeuniverse vmlinux-btf-builtin; do
	rm -rf "./$pkg"
	cp -a "/tmp/daeuniverse-openwrt-packages/$pkg" "./$pkg"
done
rm -rf /tmp/daeuniverse-openwrt-packages

# 4. 克隆官方 dae v2.1.3 源码（含子模块）到 package/dae/src
echo ">>> Cloning official daeuniverse/dae v2.1.3 (with submodules)..."
git clone --depth=1 --recurse-submodules --branch v2.1.3 https://github.com/daeuniverse/dae.git ./dae/src

# ImmortalWrt 6.18 内核自带完整 BTF (/sys/kernel/btf/vmlinux)，将 dae/Makefile 的依赖显式指向 vmlinux-btf-builtin 避免 Kconfig/apk 缺包
sed -i 's/+vmlinux-btf\([[:space:]]\)/+vmlinux-btf-builtin\1/g' ./dae/Makefile

# 5. 安装带修复版更新脚本的 v2ray-geodata（geoip + geosite + updater）
echo ">>> Installing custom v2ray-geodata..."
cp -a "$GITHUB_WORKSPACE/package/v2ray-geodata" ./

echo ">>> Packages.sh done"
