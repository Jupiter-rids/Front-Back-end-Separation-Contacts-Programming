# 通讯录后端（Flask）

基于 Flask + SQLAlchemy 的通讯录后端服务，提供联系人增删改查 REST API。

- 语言/运行时：Python 3.13（脚本会自动检测并安装）
- 框架：Flask、Flask-SQLAlchemy、Flask-CORS
- 数据库：SQLite（内置，开箱即用）
- 默认端口：5000

## 目录结构

```
Back-end-Separation-Contacts-Programming/
├─ deploy_backend.sh          # 一键部署脚本（Ubuntu）
├─ run.py                     # 启动入口
├─ requirements.txt           # 依赖
└─ src/
   ├─ app.py                  # Flask 应用工厂
   ├─ database.py             # SQLAlchemy 实例与初始化
   ├─ models.py               # 数据模型（Contact）
   └─ controller/
      └─ contacts.py         # 联系人 API 路由
```

## 快速开始（本地开发）

```bash
# 进入后端目录
cd Back-end-Separation-Contacts-Programming

# (可选) 创建虚拟环境并激活
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# 安装依赖
pip install -r requirements.txt

# 运行
python run.py
# 访问: http://localhost:5000
# API:  http://localhost:5000/api/contacts
```

## 一键部署（Ubuntu 云服务器）

脚本会：检测/安装 Python 3.13 → 创建 venv → 安装依赖 → 后台启动服务。

```bash
cd Back-end-Separation-Contacts-Programming
chmod +x deploy_backend.sh
./deploy_backend.sh
```

部署完成后：
- 服务地址：http://<服务器IP>:5000
- API 示例：http://<服务器IP>:5000/api/contacts
- 日志文件：`backend.log`

> 开放端口：请在云厂商防火墙与服务器防火墙放行 5000/tcp。

### 常用管理命令

```bash
# 查看日志
cd Back-end-Separation-Contacts-Programming
tail -f backend.log

# 查找并停止服务
pkill -f "python.*run.py"

# 重启（再次执行部署脚本）
./deploy_backend.sh
```

## API 速览

- GET    `/api/contacts`           获取全部联系人
- GET    `/api/contacts/<id>`      获取单个联系人
- POST   `/api/contacts`           新增联系人
- PUT    `/api/contacts/<id>`      更新联系人
- DELETE `/api/contacts/<id>`      删除联系人

请求/响应均为 JSON（UTF-8），已开启 CORS。

## 部署为对外网站的步骤（建议）

1) 在云服务器放行 5000 端口（或将后端接入 Nginx 反向代理，暴露 80/443）
2) 若使用域名：将域名 A 记录指向云服务器 IP
3) 使用 Nginx 将 `/api` 代理到 `http://127.0.0.1:5000`，示例：

```nginx
server {
    listen 80;
    server_name api.example.com;  # 替换为你的域名

    location / {
        return 200 'Backend is running';
        add_header Content-Type text/plain;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:5000/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```


## 故障排查

- 启动失败：查看 `backend.log`；确认 Python 版本与依赖安装成功
- 无法访问：检查防火墙是否放行 5000；或检查 Nginx 反代配置
- CORS 报错：`src/app.py` 中已启用 `CORS(app)`，如需限制来源可设置 `CORS(app, origins=['https://your-frontend.com'])`
