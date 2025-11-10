# 📒 通讯录管理系统（前后端分离）

一个基于 Flask 后端 + 纯前端（HTML + Vue3 + Axios）的通讯录示例项目：
- 💾 后端：Flask、Flask-SQLAlchemy、Flask-CORS，内置 SQLite，提供联系人 CRUD API
- 🖥️ 前端：静态页 + Nginx（Docker 运行），通过 /api 访问后端

## 📁 目录结构

```
contacts2/
├─ Back-end-Separation-Contacts-Programming/     # 后端项目
│  ├─ deploy_backend.sh       # 一键部署脚本（Ubuntu）
│  ├─ run.py                  # 启动入口
│  ├─ requirements.txt        # 依赖
│  └─ src/                    # Flask 源码
│     ├─ app.py
│     ├─ database.py
│     ├─ models.py
│     └─ controller/contacts.py
│
└─ Front-end-Separation-Contacts-Programming/    # 前端项目
   ├─ deploy_frontend.sh      # 一键部署脚本（Ubuntu）
   ├─ Dockerfile              # Nginx 镜像
   ├─ nginx.conf              # Nginx 配置（含 /api 代理）
   ├─ indext.html             # 主页面
   └─ test_api.html           # API 测试
```

## 🚀 一键部署（Ubuntu 服务器）

脚本会依次部署后端与前端：
1) 🔧 后端：检测/安装 Python 3.13、创建 venv、安装依赖、启动服务（端口 5000）
2) 🐳 前端：检测公网 IP、检测/安装 Docker、检测后端存活、构建并启动 Nginx 容器（端口 80）

```bash
# 进入项目根目录后执行
chmod +x deploy.sh
chmod +x Back-end-Separation-Contacts-Programming/deploy_backend.sh
chmod +x Front-end-Separation-Contacts-Programming/deploy_frontend.sh

./deploy.sh
```

部署成功后：
- 🌐 前端地址：`http://<服务器IP>`
- 🔗 后端 API：`http://<服务器IP>:5000/api/contacts`

> ⚠️ 注意：在云厂商与系统防火墙中放行 80/tcp 与 5000/tcp。

## 🛠️ 手动部署（可选）

- 仅后端：
```bash
cd Back-end-Separation-Contacts-Programming
./deploy_backend.sh
```
- 仅前端：
```bash
cd Front-end-Separation-Contacts-Programming
./deploy_frontend.sh
```

## ❓ 常见问题

- 🧩 前端能打开但无数据：检查后端是否运行、Nginx /api 代理是否可达、浏览器控制台是否有 CORS/网络错误。

