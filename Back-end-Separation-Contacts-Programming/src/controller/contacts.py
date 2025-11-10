from flask import Blueprint, request, jsonify
from ..models import Contact
from ..database import db

# 创建蓝图
contacts_bp = Blueprint('contacts', __name__)


@contacts_bp.route('/contacts', methods=['GET'])
def get_all_contacts():
    """
    获取所有联系人
    """
    try:
        contacts = Contact.query.all()
        return jsonify({
            'success': True,
            'data': [contact.to_dict() for contact in contacts],
            'total': len(contacts)
        })
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'获取联系人列表失败: {str(e)}'
        }), 500


@contacts_bp.route('/contacts/<int:contact_id>', methods=['GET'])
def get_contact(contact_id):
    """
    根据ID获取单个联系人
    """
    try:
        contact = Contact.query.get(contact_id)
        if not contact:
            return jsonify({
                'success': False,
                'message': '联系人不存在'
            }), 404

        return jsonify({
            'success': True,
            'data': contact.to_dict()
        })
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'获取联系人详情失败: {str(e)}'
        }), 500


@contacts_bp.route('/contacts', methods=['POST'])
def add_contact():
    """
    添加新联系人
    """
    try:
        data = request.get_json()

        # 验证必填字段
        if not data.get('name') or not data.get('phone'):
            return jsonify({
                'success': False,
                'message': '姓名和电话为必填项'
            }), 400

        # 检查电话是否已存在
        existing_contact = Contact.query.filter_by(phone=data['phone']).first()
        if existing_contact:
            return jsonify({
                'success': False,
                'message': '该电话号码已存在'
            }), 400

        # 创建新联系人
        new_contact = Contact(
            name=data['name'],
            phone=data['phone'],
            email=data.get('email', ''),
            address=data.get('address', ''),
            notes=data.get('notes', ''),
            category=data.get('category', '未分类')
        )

        db.session.add(new_contact)
        db.session.commit()

        return jsonify({
            'success': True,
            'message': '联系人添加成功',
            'data': new_contact.to_dict()
        }), 201

    except Exception as e:
        db.session.rollback()
        return jsonify({
            'success': False,
            'message': f'添加联系人失败: {str(e)}'
        }), 500


@contacts_bp.route('/contacts/<int:contact_id>', methods=['PUT'])
def update_contact(contact_id):
    """
    更新联系人信息 - 完整修复版本
    """
    try:
        # 从数据库读取联系人
        contact = Contact.query.get(contact_id)
        if not contact:
            return jsonify({
                'success': False,
                'message': '联系人不存在'
            }), 404

        data = request.get_json()
        print(f"🔧 调试: 收到更新请求 ID={contact_id}, 数据={data}")

        # 验证必要字段
        if not data.get('name') or not data.get('phone'):
            return jsonify({
                'success': False,
                'message': '姓名和电话为必填项'
            }), 400

        # 检查电话是否被其他联系人使用（排除自己）
        if data.get('phone') != contact.phone:
            existing_contact = Contact.query.filter_by(phone=data['phone']).first()
            if existing_contact and existing_contact.id != contact_id:
                return jsonify({
                    'success': False,
                    'message': '该电话号码已被其他联系人使用'
                }), 400

        # 记录原始值用于调试
        original_values = {
            'name': contact.name,
            'phone': contact.phone,
            'email': contact.email,
            'address': contact.address,
            'notes': contact.notes,
            'category': contact.category
        }

        print(f"🔧 调试: 原始值 = {original_values}")

        # 更新所有字段 - 确保即使值为空也更新
        contact.name = data.get('name', '')
        contact.phone = data.get('phone', '')
        contact.email = data.get('email', '')
        contact.address = data.get('address', '')
        contact.notes = data.get('notes', '')
        contact.category = data.get('category', '未分类')

        print(f"🔧 调试: 更新后值 = {contact.to_dict()}")

        # 提交到数据库
        db.session.commit()

        # 重新查询确保数据最新
        updated_contact = Contact.query.get(contact_id)

        return jsonify({
            'success': True,
            'message': '联系人更新成功',
            'data': updated_contact.to_dict()
        })

    except Exception as e:
        db.session.rollback()
        print(f"❌ 更新失败: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'更新联系人失败: {str(e)}'
        }), 500


@contacts_bp.route('/contacts/<int:contact_id>', methods=['DELETE'])
def delete_contact(contact_id):
    """
    删除联系人
    """
    try:
        contact = Contact.query.get(contact_id)
        if not contact:
            return jsonify({
                'success': False,
                'message': '联系人不存在'
            }), 404

        contact_name = contact.name
        db.session.delete(contact)
        db.session.commit()

        return jsonify({
            'success': True,
            'message': f'联系人 "{contact_name}" 删除成功'
        })

    except Exception as e:
        db.session.rollback()
        return jsonify({
            'success': False,
            'message': f'删除联系人失败: {str(e)}'
        }), 500

