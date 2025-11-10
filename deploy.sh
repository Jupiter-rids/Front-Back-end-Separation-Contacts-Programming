#!/bin/bash

# 通讯录项目 一键部署脚本（Ubuntu 服务器）
# 作用：依次部署后端与前端

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "=========================================="
echo "通讯录项目 一键部署脚本"
echo "=========================================="

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BACKEND_DIR="$SCRIPT_DIR/Back-end-Separation-Contacts-Programming"
FRONTEND_DIR="$SCRIPT_DIR/Front-end-Separation-Contacts-Programming"

if [ ! -d "$BACKEND_DIR" ]; then
  echo -e "${RED}未找到后端目录: $BACKEND_DIR${NC}"; exit 1; fi
if [ ! -d "$FRONTEND_DIR" ]; then
  echo -e "${RED}未找到前端目录: $FRONTEND_DIR${NC}"; exit 1; fi

# 步骤1：后端
echo -e "\n${BLUE}=== 部署后端 ===${NC}"
cd "$BACKEND_DIR"
chmod +x deploy_backend.sh || true
./deploy_backend.sh

# 步骤2：前端
echo -e "\n${BLUE}=== 部署前端 ===${NC}"
cd "$FRONTEND_DIR"
chmod +x deploy_frontend.sh || true
./deploy_frontend.sh

# 完成
echo -e "\n${GREEN}全部部署完成！${NC}"
