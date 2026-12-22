# Private Network Lab (Linux network namespaces on Ubuntu WSL)

## Topology

```
client ──── c0 ═ r0 [ router ] r1 ═ s0 ──── server
10.10.1.10      10.10.1.1    10.10.2.1     10.10.2.10
       10.10.1.0/24                10.10.2.0/24
```

## Stage 1: Addressing and routing

### Create the machines
```bash
sudo ip netns add client
sudo ip netns add router
sudo ip netns add server
```

### Cable them together
```bash
sudo ip link add c0 netns client type veth peer name r0 netns router
sudo ip link add s0 netns server type veth peer name r1 netns router
```

### Assign addresses
```bash
sudo ip -n client addr add 10.10.1.10/24 dev c0
sudo ip -n router addr add 10.10.1.1/24 dev r0
sudo ip -n router addr add 10.10.2.1/24 dev r1
sudo ip -n server addr add 10.10.2.10/24 dev s0
```

### Bring interfaces up
```bash
sudo ip -n client link set c0 up
sudo ip -n router link set r0 up
sudo ip -n router link set r1 up
sudo ip -n server link set s0 up
```

### Default gateways and forwarding
```bash
sudo ip -n client route add default via 10.10.1.1
sudo ip -n server route add default via 10.10.2.1
sudo ip netns exec router sysctl -w net.ipv4.ip_forward=1
```

### Test
```bash
sudo ip netns exec client ping -c 2 10.10.2.10
```

## Stage 2: Firewall

### Web server on the server
```bash
mkdir -p ~/labweb
echo 'lab server' > ~/labweb/index.html
sudo ip netns exec server python3 -m http.server 80 --directory ~/labweb &
```

### Rules on the router
```bash
sudo ip netns exec router nft add table inet fw
sudo ip netns exec router nft add chain inet fw forward '{ type filter hook forward priority 0; policy drop; }'
sudo ip netns exec router nft add rule inet fw forward ct state established,related accept
sudo ip netns exec router nft add rule inet fw forward ip saddr 10.10.1.10 ip daddr 10.10.2.10 tcp dport 80 accept
```

### Test
```bash
sudo ip netns exec client curl --max-time 3 http://10.10.2.10   # should work
sudo ip netns exec client ping -c 2 -W 2 10.10.2.10             # should fail
```

## Stage 3: NAT (to be verified)

```bash
sudo ip netns exec router nft add chain inet fw postrouting '{ type nat hook postrouting priority 100; }'
sudo ip netns exec router nft add rule inet fw postrouting oifname "r1" masquerade
```

Expected: the server log shows `10.10.2.1` instead of `10.10.1.10`.

## Concepts

| Term | Meaning |
|---|---|
| Namespace | An isolated network stack, acting like a separate machine |
| veth pair | A virtual cable with an interface at each end |
| `/24` | The first three numbers identify the network |
| Default gateway | Where to send traffic for other networks |
| IP forwarding | Lets the router pass packets between interfaces |
| Table | Container for chains |
| Chain | Ordered list of rules at a point in the packet's path |
| Rule | What to do with a matching packet |
| Policy | What happens when no rule matches |
| `oifname` | Interface a packet leaves through |
| masquerade | Replaces the source address with the outgoing interface's address |

## Mistakes to remember

- `add table` and `add chain` are different commands.
- `oifname` takes an interface name (`r1`), not an IP address.
- Running `add chain` again doesn't clear old rules. Use `flush chain`.
- `ping -c` needs a count: `ping -c 2 <ip>`.
- Never serve your home folder with a web server.

## Still to do

- [ ] Verify NAT
- [ ] DHCP
- [ ] DNS
- [ ] RHEL fundamentals
