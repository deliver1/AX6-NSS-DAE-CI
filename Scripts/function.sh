#!/bin/bash

function cat_kernel_config() {
  if [ -f "$1" ]; then
    cat >> "$1" <<EOF
CONFIG_BPF=y
CONFIG_BPF_SYSCALL=y
CONFIG_BPF_JIT=y
CONFIG_CGROUPS=y
CONFIG_KPROBES=y
CONFIG_NET_INGRESS=y
CONFIG_NET_EGRESS=y
CONFIG_NET_SCH_INGRESS=m
CONFIG_NET_CLS_BPF=m
CONFIG_NET_CLS_ACT=y
CONFIG_BPF_STREAM_PARSER=y
CONFIG_DEBUG_INFO=y
# CONFIG_DEBUG_INFO_REDUCED is not set
CONFIG_DEBUG_INFO_BTF=y
CONFIG_KPROBE_EVENTS=y
CONFIG_BPF_EVENTS=y
CONFIG_NET_SCH_BPF=y
CONFIG_SCHED_CLASS_EXT=y
CONFIG_PROBE_EVENTS_BTF_ARGS=y
CONFIG_IMX_SCMI_MISC_DRV=n
CONFIG_ARM64_CONTPTE=y
CONFIG_PERSISTENT_HUGE_ZERO_FOLIO=n
CONFIG_NO_PAGE_MAPCOUNT=n
CONFIG_ARM64_BRBE=y
CONFIG_NF_CONNTRACK_DSCPREMARK_EXT=y
EOF
    echo "cat_kernel_config to $1 done"
  fi
}

function cat_ebpf_config() {
  cat >> "$1" <<EOF
# eBPF & BTF
CONFIG_DEVEL=y
CONFIG_KERNEL_DEBUG_INFO=y
CONFIG_KERNEL_DEBUG_INFO_REDUCED=n
CONFIG_KERNEL_DEBUG_INFO_BTF=y
CONFIG_KERNEL_CGROUPS=y
CONFIG_KERNEL_CGROUP_BPF=y
CONFIG_KERNEL_BPF_EVENTS=y
CONFIG_BPF_TOOLCHAIN_HOST=y
CONFIG_KERNEL_XDP_SOCKETS=y
CONFIG_PACKAGE_kmod-xdp-sockets-diag=y
CONFIG_KERNEL_TRANSPARENT_HUGEPAGE=y
# CONFIG_KERNEL_TRANSPARENT_HUGEPAGE_ALWAYS is not set
CONFIG_KERNEL_TRANSPARENT_HUGEPAGE_MADVISE=y
# CONFIG_KERNEL_TRANSPARENT_HUGEPAGE_NEVER is not set
EOF
}

function set_nss_driver() {
  cat >> "$1" <<EOF
# QCA NSS 硬件加速（仅保留 AX6 纯有线主路由必需模块）
CONFIG_PACKAGE_kmod-qca-nss-dp=y
CONFIG_PACKAGE_kmod-qca-nss-drv=y
CONFIG_PACKAGE_kmod-qca-nss-drv-bridge-mgr=y
CONFIG_PACKAGE_kmod-qca-nss-drv-vlan-mgr=y
CONFIG_PACKAGE_kmod-qca-nss-drv-igs=y
CONFIG_PACKAGE_kmod-qca-nss-drv-pppoe=y
CONFIG_PACKAGE_kmod-qca-nss-drv-qdisc=y
CONFIG_PACKAGE_kmod-qca-nss-ecm=y
CONFIG_PACKAGE_kmod-qca-nss-crypto=y
CONFIG_PACKAGE_kmod-qca-nss-drv-netlink=y
EOF
}

function remove_wifi() {
  local target=$1
  local wifi_pkg_pattern='wpad-[^ ]*|hostapd-[^ ]*|kmod-ath|kmod-ath10k|kmod-ath10k-[^ ]*|kmod-ath11k|kmod-ath11k-[^ ]*|kmod-mac80211|kmod-cfg80211|ath10k-firmware-[^ ]*|ath11k-firmware-[^ ]*|ipq-wifi-[^ ]*'
  sed -i -E ":again; s/(^|[[:space:]])-?(${wifi_pkg_pattern})([[:space:]]|$)/ /g; t again; s/[[:space:]]+$//" ./target/linux/qualcommax/Makefile
  sed -i -E ":again; s/(^|[[:space:]])-?(${wifi_pkg_pattern})([[:space:]]|$)/ /g; t again; s/[[:space:]]+$//" "./target/linux/qualcommax/${target}/target.mk"
  sed -i -E ":again; s/(^|[[:space:]])-?(${wifi_pkg_pattern})([[:space:]]|$)/ /g; t again; s/[[:space:]]+$//" "./target/linux/qualcommax/image/${target}.mk"
  sed -i 's/\bkmod-qca-nss-drv-wifi-meshmgr\b//g' ./target/linux/qualcommax/Makefile
  rm -rf package/network/services/hostapd
  rm -rf package/firmware/ipq-wifi
  echo "remove_wifi (${target}) done"
}

function remove_usb_fs_tunnels() {
  # 从 qualcommax DEFAULT_PACKAGES 中剔除 AX6 无用包（无 USB、无外接存储、无废弃隧道），保留 DSA/以太网/NSS 核心
  local prune_pattern='automount|e2fsprogs|f2fs-tools|losetup|kmod-fs-ext4|kmod-fs-f2fs|kmod-usb3|kmod-usb-dwc3|kmod-usb-dwc3-qcom|kmod-usb-serial-qualcomm|kmod-qca-nss-drv-eogremgr|kmod-qca-nss-drv-gre|kmod-qca-nss-drv-l2tpv2|kmod-qca-nss-drv-lag-mgr|kmod-qca-nss-drv-map-t|kmod-qca-nss-drv-match|kmod-qca-nss-drv-mirror|kmod-qca-nss-drv-pptp|kmod-qca-nss-drv-tun6rd|kmod-qca-nss-drv-tunipip6|kmod-qca-nss-drv-vxlanmgr'
  sed -i -E ":again; s/(^|[[:space:]])-?(${prune_pattern})([[:space:]]|$)/ /g; t again; s/[[:space:]]+$//" ./target/linux/qualcommax/Makefile
  echo "remove_usb_fs_tunnels done"
}

function enable_skb_recycler() {
  cat >> "$1" <<EOF
CONFIG_KERNEL_SKB_RECYCLER=y
CONFIG_KERNEL_SKB_RECYCLER_MULTI_CPU=y
EOF
}

function generate_config() {
  local config_file=".config"
  cat "$GITHUB_WORKSPACE/Config/${WRT_CONFIG}.txt" "$GITHUB_WORKSPACE/Config/GENERAL.txt" > "$config_file"
  local target
  target=$(echo "$WRT_ARCH" | cut -d'_' -f2)

  if [[ "$WRT_CONFIG" == *"NOWIFI"* ]]; then
    remove_wifi "$target"
  fi

  remove_usb_fs_tunnels
  set_nss_driver "$config_file"
  cat_ebpf_config "$config_file"
  enable_skb_recycler "$config_file"
  cat_kernel_config "target/linux/qualcommax/${target}/config-default"
}
