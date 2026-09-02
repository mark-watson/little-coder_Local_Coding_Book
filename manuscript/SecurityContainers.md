# Using Apple Containers

This setup is more secure than a non privileged macOS account. You need the latest Apple Containers release: [https://github.com/apple/container](https://github.com/apple/container).

Follow the steps in order. Each step builds on the last.

## 1. Create the Dockerfile

Create a file named Dockerfile to provision an Ubuntu image with systemd and Ollama. The systemctl mask commands follow Apple's documented recommendations for their container environment so the VM boots fast without hanging on unavailable hardware interfaces.

```dockerfile
FROM ubuntu:24.04
ENV container container

# 1. Install base OS management dependencies
RUN apt-get update && \
    apt-get install -y \
    dbus systemd openssh-server net-tools iproute2 iputils-ping \
    curl wget vim-tiny man sudo pciutils zstd build-essential gnupg

# 2. Inject NodeSource PPA and install Node.js 22 + npm
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs

# 3. Download and install Ollama Linux binary
RUN curl -fsSL https://ollama.com/install.sh | sh

# 4. Install the little-coder framework globally
RUN npm install -g little-coder

# Clean up apt caches to minimize image size
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# 5. Systemd configuration for Apple Host Integration
RUN >/etc/machine-id && >/var/lib/dbus/machine-id
RUN systemctl set-default multi-user.target
RUN systemctl mask \
    dev-hugepages.mount \
    sys-fs-fuse-connections.mount \
    systemd-update-utmp.service \
    systemd-tmpfiles-setup.service \
    console-getty.service
RUN systemctl disable networkd-dispatcher.service
RUN sed -i -e 's/^AcceptEnv LANG LC_\*$/#AcceptEnv LANG LC_*/' /etc/ssh/sshd_config
```

## 2. Start the container system and build the image

```bash
container system start
container build -t local/ollama-machine:latest .
```

The first build can take a few minutes.

## 3. Create the machine

```bash
container machine create local/ollama-machine:latest --name little-coder-env
container machine set -n little-coder-env cpus=8 memory=16G
```

You only create the machine once. To reclaim all disk space later, stop and remove it (see step 6).

## 4. Open a shell and start Ollama inside the VM

```bash
container machine run -n little-coder-env
```

Inside the container shell:

```bash
sudo systemctl enable ollama
sudo systemctl start ollama
sudo systemctl status ollama
ollama pull gemma4:12b-it-qat
```

You only need to download the model once to the container.

## 5. Run little-coder and work

Inside the same container shell:

```bash
little-coder --model ollama/gemma4:12b-it-qat
```

When done, leave the session and stop the container:

```bash
exit
container machine stop little-coder-env
```

## 6. Useful commands

```bash
# Drop into a shell again (fresh boot cycle)
container machine run -n little-coder-env

# Gracefully halt the kernel
container machine stop little-coder-env

# Delete the container
container machine rm little-coder-env

# Reclaim all disk space
container machine stop little-coder-env
container machine rm little-coder-env
container image rm local/ollama-machine:latest
```
