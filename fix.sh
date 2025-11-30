#!/bin/bash
set -e
echo "开始处理甲骨文 Ampere A1 地狱机..."
sudo cp /etc/apt/sources.list /etc/apt/sources.list.bak
echo "deb [arch=arm64] http://ports.ubuntu.com/ubuntu-ports focal main restricted universe multiverse" | sudo tee /etc/apt/sources.list
echo "deb [arch=arm64] http://ports.ubuntu.com/ubuntu-ports focal-updates main restricted universe multiverse" | sudo tee -a /etc/apt/sources.list
echo "deb [arch=arm64] http://ports.ubuntu.com/ubuntu-ports focal-security main restricted universe multiverse" | sudo tee -a /etc/apt/sources.list
sudo apt update
sudo apt install -y docker.io
sudo bash -c 'cat > /etc/init.d/docker-start << "EOF"
#!/bin/sh
### BEGIN INIT INFO
# Provides:          docker-start
# Required-Start:    $remote_fs $syslog
# Required-Stop:     $remote_fs $syslog
# Default-Start:     2 3 4 5
# Default-Stop:      0 1 6
# Short-Description: Start dockerd at boot
### END INIT INFO
case "$1" in
  start)
    echo "Starting dockerd..."
    /usr/bin/dockerd > /var/log/dockerd.log 2>&1 &
    ;;
  stop)
    pkill dockerd || true
    ;;
  *)
    echo "Usage: $0 {start|stop}"
    exit 1
    ;;
esac
exit 0
EOF'
sudo chmod +x /etc/init.d/docker-start
sudo update-rc.d docker-start defaults 99
sudo /etc/init.d/docker-start start
sleep 5
if sudo docker ps >/dev/null 2>&1; then
    echo "✅ A1 地狱机 Docker 已永久救活！"
else
    echo "❌ 失败，查看 /var/log/dockerd.log"
    exit 1
fi
