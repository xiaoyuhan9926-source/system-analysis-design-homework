#!/usr/bin/env bash
# 启贝口腔系统 · 阿里云 ECS 一键部署脚本
# 用法：把整个 qibei-system 目录上传到服务器，然后执行 bash deploy/deploy.sh
set -e

echo "==> 1/5 检查 Docker"
if ! command -v docker >/dev/null 2>&1; then
  echo "未检测到 Docker，使用阿里云镜像源安装（国内网络可访问）..."
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update -y
    apt-get install -y docker.io docker-compose-plugin 2>/dev/null || apt-get install -y docker.io
  elif command -v yum >/dev/null 2>&1; then
    yum install -y docker docker-compose-plugin || yum install -y docker
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y docker docker-compose-plugin || dnf install -y docker
  else
    echo "无法自动安装 Docker，请手动安装后重试"; exit 1
  fi
  systemctl enable docker && systemctl start docker
fi
docker --version

echo "==> 2/5 检查 docker compose"
# Ubuntu 22.04 自带源没有 docker-compose-plugin，优先装 docker-compose（老版，功能等价）
if ! command -v docker-compose >/dev/null 2>&1 && ! docker compose version >/dev/null 2>&1; then
  echo "未检测到 docker compose，安装 docker-compose ..."
  if command -v apt-get >/dev/null 2>&1; then
    apt-get install -y docker-compose || { echo "docker-compose 安装失败"; exit 1; }
  elif command -v yum >/dev/null 2>&1; then
    yum install -y docker-compose || { echo "docker-compose 安装失败"; exit 1; }
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y docker-compose || { echo "docker-compose 安装失败"; exit 1; }
  fi
fi
# 让 `docker compose`（空格）也能用：建 CLI 插件兼容链接
if ! docker compose version >/dev/null 2>&1 && command -v docker-compose >/dev/null 2>&1; then
  mkdir -p /usr/local/lib/docker/cli-plugins
  ln -sf "$(command -v docker-compose)" /usr/local/lib/docker/cli-plugins/docker-compose
  echo "已创建 docker compose 兼容链接"
fi
if command -v docker-compose >/dev/null 2>&1; then
  docker-compose version
elif ! docker compose version >/dev/null 2>&1; then
  echo "docker compose 安装失败，请手动处理"; exit 1
fi

echo "==> 3/5 开放防火墙端口"
if command -v ufw >/dev/null 2>&1; then
  ufw allow 80/tcp || true
  ufw allow 443/tcp || true
  ufw allow 3306/tcp || true
fi
echo "重要：还需在阿里云控制台【安全组】放行 80 / 443 / 3306 端口！"
echo "      3306 用于数据库工具连接查看，演示结束后可关闭该规则"

echo "==> 4/5 构建并启动服务"
cd "$(dirname "$0")/.."
# 修复网页文件权限：Nginx 容器内以 nginx 用户运行，需保证 web 目录全局可读
# 否则会报 stat() failed (13: Permission denied) 导致 500
chmod -R a+rX web deploy 2>/dev/null || true
docker compose up -d --build

echo "==> 5/5 健康检查"
sleep 5
curl -s http://127.0.0.1/api/health || echo "API 尚未就绪，请稍后重试"
echo ""
echo "部署完成！所有服务均在阿里云 ECS 上运行，24 小时可访问"
echo "  管理端：http://服务器公网IP/staff.html"
echo "  患者端：http://服务器公网IP/patient.html"
echo "  接口：  http://服务器公网IP/api/health"
echo "  表统计：http://服务器公网IP/api/db/tables"
echo "  数据库：服务器公网IP:3306 / qibei_ops / qibei / qibei123456"
echo ""
echo "小程序上线还需：备案域名 + HTTPS 证书 + 微信公众平台配置 request 合法域名"
