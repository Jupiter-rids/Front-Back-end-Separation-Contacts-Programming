#!/bin/bash

# 通讯录后端一键部署脚本
# 功能：检测并安装 Python 3.13，安装依赖，启动后端服务

set -e  # 遇到错误立即退出

echo "=========================================="
echo "通讯录后端部署脚本"
echo "=========================================="

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# 配置
PYTHON_VERSION="3.13"
BACKEND_PORT=5000
VENV_DIR="venv"

# 检查是否为 root 用户
check_root() {
    if [ "$EUID" -eq 0 ]; then 
        echo -e "${YELLOW}警告: 不建议使用 root 用户运行此脚本${NC}"
        read -p "是否继续? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
}

# 检测并安装 Python 3.13
install_python313() {
    echo -e "${GREEN}[1/4] 检测 Python 版本...${NC}"
    
    # 检查是否已安装 Python 3.13
    if command -v python3.13 &> /dev/null; then
        PYTHON_CMD="python3.13"
        PYTHON_VERSION_INSTALLED=$(python3.13 --version 2>&1 | awk '{print $2}')
        echo -e "${GREEN}✓ Python $PYTHON_VERSION_INSTALLED 已安装${NC}"
        return 0
    fi
    
    # 检查是否有 python3
    if command -v python3 &> /dev/null; then
        PYTHON3_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
        echo -e "${YELLOW}检测到 Python $PYTHON3_VERSION${NC}"
        
        # 检查版本是否 >= 3.13
        if python3 -c "import sys; exit(0 if sys.version_info >= (3, 13) else 1)" 2>/dev/null; then
            PYTHON_CMD="python3"
            echo -e "${GREEN}✓ Python 版本满足要求${NC}"
            return 0
        fi
    fi
    
    echo -e "${YELLOW}未检测到 Python 3.13，开始安装...${NC}"
    
    # 检测系统类型
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
    else
        echo -e "${RED}无法检测操作系统类型${NC}"
        exit 1
    fi
    
    case $OS in
        ubuntu|debian)
            echo "更新软件包列表..."
            sudo apt-get update
            
            echo "安装编译依赖..."
            sudo apt-get install -y build-essential zlib1g-dev libncurses5-dev \
                libgdbm-dev libnss3-dev libssl-dev libreadline-dev libffi-dev \
                libsqlite3-dev wget libbz2-dev
            
            echo "下载并编译 Python 3.13..."
            cd /tmp
            PYTHON_TAR="Python-3.13.0.tgz"
            if [ ! -f "$PYTHON_TAR" ]; then
                wget https://www.python.org/ftp/python/3.13.0/$PYTHON_TAR
            fi
            tar -xzf $PYTHON_TAR
            cd Python-3.13.0
            
            ./configure --enable-optimizations --prefix=/usr/local
            make -j$(nproc)
            sudo make altinstall
            
            PYTHON_CMD="python3.13"
            cd "$SCRIPT_DIR"
            ;;
        centos|rhel|fedora)
            echo "安装编译依赖..."
            sudo yum groupinstall -y "Development Tools"
            sudo yum install -y zlib-devel bzip2-devel openssl-devel ncurses-devel \
                sqlite-devel readline-devel tk-devel gdbm-devel db4-devel \
                libpcap-devel xz-devel libffi-devel wget
            
            echo "下载并编译 Python 3.13..."
            cd /tmp
            PYTHON_TAR="Python-3.13.0.tgz"
            if [ ! -f "$PYTHON_TAR" ]; then
                wget https://www.python.org/ftp/python/3.13.0/$PYTHON_TAR
            fi
            tar -xzf $PYTHON_TAR
            cd Python-3.13.0
            
            ./configure --enable-optimizations --prefix=/usr/local
            make -j$(nproc)
            sudo make altinstall
            
            PYTHON_CMD="python3.13"
            cd "$SCRIPT_DIR"
            ;;
        *)
            echo -e "${RED}不支持的操作系统: $OS${NC}"
            echo "请手动安装 Python 3.13 后重新运行此脚本"
            exit 1
            ;;
    esac
    
    echo -e "${GREEN}✓ Python 3.13 安装完成${NC}"
}

# 创建虚拟环境
create_venv() {
    echo -e "${GREEN}[2/4] 创建虚拟环境...${NC}"
    
    if [ -d "$VENV_DIR" ]; then
        echo -e "${YELLOW}虚拟环境已存在，跳过创建${NC}"
    else
        $PYTHON_CMD -m venv "$VENV_DIR"
        echo -e "${GREEN}✓ 虚拟环境创建完成${NC}"
    fi
}

# 安装依赖
install_dependencies() {
    echo -e "${GREEN}[3/4] 安装 Python 依赖...${NC}"
    
    source "$VENV_DIR/bin/activate"
    
    # 升级 pip
    pip install --upgrade pip
    
    # 安装依赖
    if [ -f "requirements.txt" ]; then
        pip install -r requirements.txt
        echo -e "${GREEN}✓ 依赖安装完成${NC}"
    else
        echo -e "${RED}错误: 未找到 requirements.txt${NC}"
        exit 1
    fi
    
    deactivate
}

# 启动服务
start_service() {
    echo -e "${GREEN}[4/4] 启动后端服务...${NC}"
    
    # 检查端口是否被占用
    if lsof -Pi :$BACKEND_PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        echo -e "${YELLOW}端口 $BACKEND_PORT 已被占用，尝试停止现有服务...${NC}"
        PID=$(lsof -ti:$BACKEND_PORT)
        if [ ! -z "$PID" ]; then
            kill -9 $PID 2>/dev/null || true
            sleep 2
        fi
    fi
    
    # 激活虚拟环境并启动
    source "$VENV_DIR/bin/activate"
    
    echo -e "${GREEN}启动 Flask 应用...${NC}"
    echo -e "${GREEN}后端服务地址: http://0.0.0.0:$BACKEND_PORT${NC}"
    echo -e "${GREEN}API 地址: http://0.0.0.0:$BACKEND_PORT/api/contacts${NC}"
    echo -e "${YELLOW}按 Ctrl+C 停止服务${NC}"
    echo ""
    
    # 使用 nohup 在后台运行，并保存日志
    nohup $PYTHON_CMD run.py > backend.log 2>&1 &
    BACKEND_PID=$!
    
    # 等待服务启动
    sleep 3
    
    # 检查服务是否启动成功
    if ps -p $BACKEND_PID > /dev/null; then
        echo -e "${GREEN}✓ 后端服务启动成功 (PID: $BACKEND_PID)${NC}"
        echo -e "${GREEN}日志文件: $SCRIPT_DIR/backend.log${NC}"
        echo ""
        echo "查看日志: tail -f $SCRIPT_DIR/backend.log"
        echo "停止服务: kill $BACKEND_PID"
    else
        echo -e "${RED}✗ 后端服务启动失败，请查看日志: $SCRIPT_DIR/backend.log${NC}"
        exit 1
    fi
    
    deactivate
}

# 主函数
main() {
    check_root
    install_python313
    create_venv
    install_dependencies
    start_service
    
    echo ""
    echo "=========================================="
    echo -e "${GREEN}部署完成！${NC}"
    echo "=========================================="
}

# 运行主函数
main

