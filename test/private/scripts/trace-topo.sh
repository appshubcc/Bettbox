#!/bin/bash
for n in h r1 r2 d; do ip netns del $n 2>/dev/null; ip netns add $n; ip netns exec $n ip link set lo up; done
link() { ip link add $1 netns $2 type veth peer name $3 netns $4; }
link h0 h r1a r1; link r1b r1 r2a r2; link r2b r2 d0 d
ip -n h addr add 10.1.0.1/24 dev h0; ip -n h link set h0 up
ip -n r1 addr add 10.1.0.2/24 dev r1a; ip -n r1 addr add 10.2.0.1/24 dev r1b; ip -n r1 link set r1a up; ip -n r1 link set r1b up
ip -n r2 addr add 10.2.0.2/24 dev r2a; ip -n r2 addr add 10.3.0.1/24 dev r2b; ip -n r2 link set r2a up; ip -n r2 link set r2b up
ip -n d addr add 10.3.0.2/24 dev d0; ip -n d link set d0 up
ip -n h route add default via 10.1.0.2
ip -n r1 route add 10.3.0.0/24 via 10.2.0.2
ip -n r2 route add 10.1.0.0/24 via 10.2.0.1
ip -n d route add default via 10.3.0.1
for n in r1 r2; do ip netns exec $n sysctl -qw net.ipv4.ip_forward=1; done
