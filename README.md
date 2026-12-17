# Minecraft Server on Kubernetes

![Minecraft world banner](assets/minecraft-banner.jpg)

Spin up a **Paper** Minecraft server on Kubernetes with persistent world storage, powered by the [`itzg/minecraft-server`](https://github.com/itzg/docker-minecraft-server) image.

## Layout

```
.
├── assets/
│   └── minecraft-banner.jpg
├── k8s/
│   ├── namespace.yaml      # Namespace: minecraft
│   ├── pvc.yaml            # 10Gi volume for world /data
│   ├── configmap.yaml      # Server settings (TYPE, MEMORY, MOTD, …)
│   ├── secret.yaml         # RCON password
│   ├── statefulset.yaml    # Minecraft pod
│   └── service.yaml        # LoadBalancer + headless service
├── kustomization.yaml
├── Makefile
└── README.md
```

## Prerequisites

- A working Kubernetes cluster (`kubectl` configured)
- A default StorageClass that can provision `ReadWriteOnce` volumes
- At least ~3Gi of free RAM for the pod (requests 2Gi, limit 3Gi)

## Quick start

```bash
# 1) Change the RCON password in k8s/secret.yaml

# 2) Deploy
make apply
# or: kubectl apply -k .

# 3) Wait until Ready
kubectl -n minecraft get pods -w

# 4) Get the public address (cloud LoadBalancer)
kubectl -n minecraft get svc minecraft
```

Connect with the Minecraft client to:

`<EXTERNAL-IP>:25565`

### Local clusters (minikube / kind / Docker Desktop)

LoadBalancer often has no real external IP. Use port-forward instead:

```bash
make port-forward
```

Then connect to `localhost:25565`.

Or switch the Service to `NodePort` in `k8s/service.yaml` and use the node IP plus the assigned nodePort.

## Configuration

Edit `k8s/configmap.yaml`, then re-apply:

```bash
make apply
kubectl -n minecraft rollout restart statefulset/minecraft
```

Useful keys:

| Key | Default | Notes |
|-----|---------|--------|
| `TYPE` | `PAPER` | Also: `VANILLA`, `FABRIC`, `FORGE`, `SPIGOT`, … |
| `VERSION` | `LATEST` | e.g. `1.21.4` |
| `MEMORY` | `2G` | Keep under the pod memory limit |
| `MOTD` | … | Server list message |
| `OPS` | empty | Comma-separated usernames |
| `ONLINE_MODE` | `true` | Set `false` only for offline / cracked testing |
| `WHITELIST` | empty | Comma-separated usernames |

RCON password lives in `k8s/secret.yaml` (`RCON_PASSWORD`).

## Ops

```bash
make status          # pods / pvc / svc
make logs            # live logs
make rcon            # interactive console (say, op, whitelist, …)
make delete          # remove the whole namespace (deletes PVC + world!)
```

## Notes

- World and plugins persist on the `minecraft-data` PVC under `/data`.
- `preStop` sends `stop` via RCON so the world saves cleanly before the pod exits.
- Do not scale above `replicas: 1` — vanilla/Paper is single-process and the PVC is `ReadWriteOnce`.
