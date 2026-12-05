#!/bin/bash
# 360T7 Mesh 回程诊断与改造脚本
# 用法: 在能 SSH 到两台路由器的机器上运行

ROUTER_MAIN="root@192.168.9.1"
ROUTER_MESH="root@192.168.9.2"
IPHONE_IP="192.168.9.231"

echo "========================================="
echo "  360T7 Mesh 回程诊断与改造"
echo "========================================="

# --- 诊断 ---
echo ""
echo "=== 1. 检查回程链路 ==="
ssh $ROUTER_MESH "iw dev wlan1 station dump 2>/dev/null || iw dev wlan0 station dump 2>/dev/null"
ssh $ROUTER_MAIN "iw dev wlan1 station dump 2>/dev/null || iw dev wlan0 station dump 2>/dev/null"

echo ""
echo "=== 2. Ping 测试 iPhone ==="
ping -c 20 -i 0.2 $IPHONE_IP

echo ""
echo "=== 3. Mesh 邻居表 ==="
ssh $ROUTER_MESH "iw dev wlan1 mpath dump 2>/dev/null || iw dev wlan0 mpath dump 2>/dev/null"
ssh $ROUTER_MAIN "iw dev wlan1 mpath dump 2>/dev/null || iw dev wlan0 mpath dump 2>/dev/null"

# --- 改造（仅在确认需要时取消注释）---
# echo ""
# echo "=== 4. 备份配置 ==="
# ssh $ROUTER_MAIN "cp /etc/config/wireless /etc/config/wireless.bak.5gmesh"
# ssh $ROUTER_MESH "cp /etc/config/wireless /etc/config/wireless.bak.5gmesh"
#
# echo "=== 5. 主路由改 5G Mesh ==="
# ssh $ROUTER_MAIN "
#   uci delete wireless.mesh_radio0
#   uci set wireless.mesh_radio1=wifi-iface
#   uci set wireless.mesh_radio1.device='radio1'
#   uci set wireless.mesh_radio1.mode='mesh'
#   uci set wireless.mesh_radio1.mesh_id='greenzx-mesh'
#   uci set wireless.mesh_radio1.encryption='none'
#   uci set wireless.mesh_radio1.mesh_fwding='1'
#   uci set wireless.mesh_radio1.network='lan'
#   uci set wireless.mesh_radio1.noscan='1'
#   uci commit wireless
# "
#
# echo "=== 6. Mesh节点改 5G Mesh ==="
# ssh $ROUTER_MESH "
#   uci delete wireless.@wifi-iface[2]
#   uci set wireless.mesh_radio1=wifi-iface
#   uci set wireless.mesh_radio1.device='radio1'
#   uci set wireless.mesh_radio1.mode='mesh'
#   uci set wireless.mesh_radio1.mesh_id='greenzx-mesh'
#   uci set wireless.mesh_radio1.encryption='none'
#   uci set wireless.mesh_radio1.mesh_fwding='1'
#   uci set wireless.mesh_radio1.network='lan'
#   uci set wireless.mesh_radio1.noscan='1'
#   uci commit wireless
# "
#
# echo "=== 7. 重启主路由 ==="
# ssh $ROUTER_MAIN "reboot"
#
# echo "=== 8. 物理量电重启 Mesh 节点 ==="
# echo "请手动断电重启 192.168.9.2"
#
# echo "=== 9. 验证 ==="
# sleep 60
# ping -c 5 $ROUTER_MESH
# ssh $ROUTER_MESH "iw dev wlan1 mpath dump 2>/dev/null"
