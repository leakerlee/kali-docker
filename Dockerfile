FROM kalilinux/kali-rolling

# 非交互，避免 debconf 警告
ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8

# 基础工具 + 无头工具集
# kali-linux-headless 已包含 metasploit-framework、nmap、sqlmap 等常用 CLI 工具
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        kali-linux-headless \
        iputils-ping \
        iproute2 \
        net-tools \
        dnsutils \
        curl \
        wget \
        git \
        ca-certificates \
        vim-tiny \
        sliver && \
    rm -rf /var/lib/apt/lists/*

# 确保 ping 具备原始套接字能力
RUN if command -v setcap >/dev/null 2>&1; then \
        setcap cap_net_raw+ep /usr/bin/ping || true; \
    fi

# 缓存破坏参数：只让升级层在传入新值时重新执行
ARG CACHE_BUST=1

# 升级层放在最后，每次传新 CACHE_BUST 只重跑这一层
RUN echo "cache bust: ${CACHE_BUST}" && \
    apt-get update && \
    apt-get -y full-upgrade && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /root

# 共享数据目录，运行时挂载宿主机目录到这里
VOLUME ["/root/data"]

CMD ["/bin/bash"]
