#!/bin/bash
set -e
. "$(dirname "$(realpath "$0")")/function.sh"

# 移除 attendedsysupgrade
find ./feeds/luci/collections/ -type f -name "Makefile" -exec sed -i "/attendedsysupgrade/d" {} +

# 修改默认主题为 argon
find ./feeds/luci/collections/ -type f -name "Makefile" -exec sed -i "s/luci-theme-bootstrap/luci-theme-$WRT_THEME/g" {} +

# 修改固件升级页默认 IP 与系统页编译日期标识
find ./feeds/luci/modules/luci-mod-system/ -type f -name "flash.js" -exec sed -i "s/192\.168\.[0-9]*\.[0-9]*/$WRT_IP/g" {} +
find ./feeds/luci/modules/luci-mod-status/ -type f -name "10_system.js" -exec sed -i "s/(\(luciversion || ''\))/(\1) + (' \/ AX6-NSS-DAE-$WRT_DATE')/g" {} +

# 修改默认 IP 地址与主机名
CFG_FILE="./package/base-files/files/bin/config_generate"
sed -i "s/192\.168\.[0-9]*\.[0-9]*/$WRT_IP/g" "$CFG_FILE"
sed -i "s/hostname='.*'/hostname='$WRT_NAME'/g" "$CFG_FILE"

# 修复南大镜像站域名拼写（mirrors.nju.edu.cn，原仓库少了个 s）
CHN_DEF="./package/emortal/default-settings/files/99-default-settings-chinese"
if [ -f "$CHN_DEF" ]; then
	sed -i 's|mirrors\.vsean\.net/openwrt|mirrors.nju.edu.cn/immortalwrt|g' "$CHN_DEF"
fi

# dropbear 接口选项兼容
if [ -f "./package/network/services/dropbear/files/dropbear.config" ]; then
	sed -i "s/DirectInterface/Interface/g" ./package/network/services/dropbear/files/dropbear.config
fi

# 强制开启基础中文与主题配置
cat >> ./.config <<EOF
CONFIG_PACKAGE_luci=y
CONFIG_LUCI_LANG_zh_Hans=y
CONFIG_PACKAGE_luci-theme-$WRT_THEME=y
CONFIG_PACKAGE_luci-app-$WRT_THEME-config=y
EOF

# 手动追加插件项
if [ -n "$WRT_PACKAGE" ]; then
	echo -e "$WRT_PACKAGE" >> ./.config
fi

# 高通无 Wi-Fi 内存布局：切换到 ipq8074-nowifi.dtsi 回收 Q6 预留内存
DTS_PATH="./target/linux/qualcommax/dts/"
if [[ "${WRT_TARGET^^}" == *"QUALCOMMAX"* ]]; then
	if [[ "${WRT_CONFIG,,}" == *"nowifi"* || ("${WRT_CONFIG,,}" == *"wifi"* && "${WRT_CONFIG,,}" == *"no"*) ]]; then
		find "$DTS_PATH" -type f ! -iname '*nowifi*' -exec sed -i 's/ipq\(6018\|8074\)\.dtsi/ipq\1-nowifi.dtsi/g' {} +
		echo "qualcommax nowifi dtsi applied!"
	fi
fi
