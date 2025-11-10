from flask import Flask, jsonify
from flask_cors import CORS
from .database import db
from .controller.contacts import contacts_bp


def create_app():
    app = Flask(__name__)

    # 配置
    app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///contacts.db'
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
    app.config['JSON_AS_ASCII'] = False

    # 初始化扩展
    db.init_app(app)
    CORS(app)

    # 添加测试路由
    @app.route('/')
    def index():
        return jsonify({
            'message': '通讯录后端服务运行正常',
            'version': '1.0.0',
            'api_docs': {
                '获取所有联系人': 'GET /api/contacts',
                '添加联系人': 'POST /api/contacts',
                '更新联系人': 'PUT /api/contacts/<id>',
                '删除联系人': 'DELETE /api/contacts/<id>'
            }
        })

    # 注册蓝图
    app.register_blueprint(contacts_bp, url_prefix='/api')

    return app

