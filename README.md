# Automatically set the Transmission port to the available Proton VPN port

Proton VPN randomly assigns a port when you enable port forwarding. This is inconvenient when using a BitTorrent client, which benefits from port forwarding to get the best download speeds, as the client needs updating every time.

This repo contains all you need to automatically get the port from your VPN and assign it to Transmission using Docker Compose.

**The files here are to be used as a template. They will need to be tailored to your needs.**

## Setup

Create your WireGuard config through Proton VPN's web UI. Make sure you have port forwarding enabled.

### [`docker-compose.yml`](docker-compose.yml)

Update the paths in this file to point to where you want to store your WireGuard config and Transmission data.

If you want other services to sit behind the VPN then you will want to use these lines:

```yaml
  service_name:
    network_mode: service:wireguard
    depends_on:
      - wireguard
```

`network_mode: service:wireguard` binds the service to the VPN network and `depends_on` tells the service to wait for WireGuard to start. If these services have ports that need exposed then they need added to the `ports` section of `wireguard`.

The `environment` section under `natpmpc` is commented out. Uncomment this if you need to change the Transmission endpoint. You shouldn't need to do this unless you have a specialist setup.

### [`natpmpc-entry.sh`](natpmpc-entry.sh)

This is the script which monitors the port and updates Transmission. You shouldn't need to change this file.

### [`natpmpc.dockerfile`](natpmpc.dockerfile)

This defines the image which will run the `natpmpc-entry.sh` script. You shouldn't need to change this file.