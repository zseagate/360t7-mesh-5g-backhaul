# 360T7 路由器 5G Mesh 回程改造记录

## 概述

将 360T7 主路由与 Mesh 节点的无线回程从 2.4GHz 迁移到 5GHz，大幅提升回程带宽和稳定性。

- 主路由：`192.168.9.1`（OpenWrt 24.10.5, mediatek/filogic）
- Mesh 节点：`192.168.9.2`（OpenWrt 24.10.5, mediatek/filogic）
- 客户端：iPhone SE2（`192.168.9.231`，卧室）

## 改造前问题

2.4G Mesh 回程链路严重劣化：

| 指标 | 数值 | 评价 |
|------|------|------|
| 主路由侧接收信号 | **-98 dBm** | 接近底噪，链路崩溃边缘 |
| TX 速率 | 34.4 Mbps (HE-MCS 1) | 极低 |
| TX 失败率 | **35.1%** | 每 3 个包丢 1 个 |
| 回程有效吞吐 | ~10-15 Mbps | 严重瓶颈 |
| Mesh metric | 269 | 偏高 |

后果：iPhone SE2 空口协商 1200 Mbps 但端到端仅 10-15 Mbps，跨节点延迟 50-100ms。

## 改造步骤

### 1. 备份两台路由器配置

```bash
# 两台路由器分别执行
cp /etc/config/wireless /etc/config/wireless.bak.5gmesh
```

### 2. Mesh 节点 (192.168.9.2) — 删除 2.4G mesh，新建 5G mesh

```bash
uci delete wireless.@wifi-iface[2]    # 删除 2.4G mesh

uci set wireless.mesh_radio1=wifi-iface
uci set wireless.mesh_radio1.device='radio1'
uci set wireless.mesh_radio1.mode='mesh'
uci set wireless.mesh_radio1.mesh_id='greenzx-mesh'
uci set wireless.mesh_radio1.encryption='none'
uci set wireless.mesh_radio1.mesh_fwding='1'
uci set wireless.mesh_radio1.network='lan'
uci set wireless.mesh_radio1.noscan='1'

uci commit wireless
```

### 3. 主路由 (192.168.9.1) — 删除 2.4G mesh，新建 5G mesh

```bash
uci delete wireless.mesh_radio0    # 删除 2.4G mesh

uci set wireless.mesh_radio1=wifi-iface
uci set wireless.mesh_radio1.device='radio1'
uci set wireless.mesh_radio1.mode='mesh'
uci set wireless.mesh_radio1.mesh_id='greenzx-mesh'
uci set wireless.mesh_radio1.encryption='none'
uci set wireless.mesh_radio1.mesh_fwding='1'
uci set wireless.mesh_radio1.network='lan'
uci set wireless.mesh_radio1.noscan='1'

uci commit wireless
```

### 4. 重启路由器

> ⚠️ **重要：两台路由器不能同时 reload！** 同时执行 `wifi reload` 会导致双方都断连、无法组网。
> 正确做法：先改主路由并重启，再改 Mesh 节点并重启。

```bash
# 主路由
reboot

# 等主路由恢复后，物理量电重启 Mesh 节点
```

### 5. 验证

```bash
# 检查 Mesh 邻居表（两台路由器都应显示对方）
iw dev wlan1 mpath dump

# 检查回程信号
iw dev wlan1 station dump
```

## 改造后效果

| 指标 | 改造前 (2.4G) | 改造后 (5G) | 提升 |
|------|-------------|------------|------|
| 回程信号 | -98 dBm | **-45 dBm** | +53 dB |
| TX 速率 | 34.4 Mbps | **1200.9 Mbps** | 35 倍 |
| RX 速率 | 68.8 Mbps | **1200.9 Mbps** | 17 倍 |
| TX 失败率 | 35.1% | **3.1%** | ↓ 90% |
| Mesh metric | 269 | **8** | ↓ 97% |
| 预期吞吐 | 30 Mbps | **978 Mbps** | 33 倍 |
| 跨节点延迟 | 50-100ms | **<1ms** | ↓ 50-100 倍 |
| iPhone→互联网 | ~100ms | **~5ms** | ↓ 20 倍 |

## 回滚方法

如果需要回滚到 2.4G Mesh：

```bash
# 两台路由器分别执行
cp /etc/config/wireless.bak.5gmesh /etc/config/wireless
uci commit wireless
reboot
```

## 环境信息

- 路由器固件：OpenWrt 24.10.5 (BleachWrt)
- 平台：mediatek/filogic, aarch64_cortex-a53
- 2.4G 配置：信道 1, HE20, txpower 27
- 5G 配置：信道 149, HE80, txpower 29
- Mesh ID：greenzx-mesh
- 加密：WPA2-PSK (客户端), 无加密 (Mesh 回程)
