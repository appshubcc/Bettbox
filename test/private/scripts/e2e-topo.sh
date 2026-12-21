#!/bin/bash
for n in cli mid srv; do ip netns del $n 2>/dev/null; ip netns add $n; ip netns exec $n ip link set lo up; done
ip link add cli0 netns cli type veth peer name m0 netns mid
ip link add m1 netns mid type veth peer name srv0 netns srv
ip -n cli addr add 10.10.0.1/24 dev cli0; ip -n cli link set cli0 up; ip -n cli route add default via 10.10.0.2
ip -n mid addr add 10.10.0.2/24 dev m0; ip -n mid addr add 10.20.0.1/24 dev m1; ip -n mid link set m0 up; ip -n mid link set m1 up
ip -n srv addr add 10.20.0.2/24 dev srv0; ip -n srv link set srv0 up; ip -n srv route add default via 10.20.0.1
ip netns exec mid sysctl -qw net.ipv4.ip_forward=1
