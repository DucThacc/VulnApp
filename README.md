# VulnBookStore - Vulnerable Book Store Web Application

## Mô tả dự án
Ứng dụng web bán sách có chủ đích chứa các lỗ hổng bảo mật để phục vụ mục đích nghiên cứu và thử nghiệm hệ thống IDS/IPS và WAF.

## Cấu trúc dự án
```
VulnApp/
├── app/                    # Web application
│   ├── static/            # CSS, JS, images
│   ├── templates/         # HTML templates
│   ├── models/            # Database models
│   ├── routes/            # Application routes
│   └── app.py            # Main application
├── waf/                   # WAF configuration
│   └── modsecurity/      # ModSecurity rules
├── database/              # Database scripts
├── docker/                # Docker configurations
├── picture/               # Book images
└── docker-compose.yml     # Docker Compose
```

## Các lỗ hổng bảo mật được tích hợp

### 1. SQL Injection (SQLi)
- Tìm kiếm sách không có parameterized queries
- Login form với raw SQL queries
- Lọc sách theo category

### 2. Cross-Site Scripting (XSS)
- Stored XSS trong reviews/comments
- Reflected XSS trong search
- DOM-based XSS

### 3. Broken Authentication
- Weak password policy
- Session fixation
- No brute force protection
- Predictable session IDs

### 4. Insecure Direct Object References (IDOR)
- Truy cập đơn hàng của người khác qua order ID
- Chỉnh sửa thông tin user khác

### 5. Cross-Site Request Forgery (CSRF)
- Không có CSRF token protection
- State-changing operations qua GET

### 6. Sensitive Data Exposure
- Passwords stored in plain text hoặc weak hash
- API keys trong source code
- Debug mode enabled

### 7. Missing Access Control
- Admin functions không có authorization check
- Vertical privilege escalation
- Horizontal privilege escalation

### 8. Security Misconfiguration
- Directory listing enabled
- Verbose error messages
- Default credentials

### 9. Using Components with Known Vulnerabilities
- Outdated libraries
- Vulnerable dependencies

### 10. Insufficient Logging & Monitoring
- Không log security events
- Không detect suspicious activities

## Cài đặt và chạy

### Yêu cầu
- Docker
- Docker Compose

### Chạy ứng dụng
```bash
# Clone repository
git clone <repository-url>
cd VulnApp

# Start services
docker-compose up -d

# Stop services
docker-compose down
```

### Truy cập
- Web App: http://localhost:8080
- Admin Panel: http://localhost:8080/admin
- WAF Dashboard: http://localhost:9000

### Credentials mặc định
- Admin: `admin / admin123`
- User: `user / user123`

## WAF Configuration

WAF sử dụng ModSecurity với OWASP Core Rule Set (CRS) để:
- Phát hiện và chặn SQL Injection
- Phát hiện và chặn XSS
- Chặn path traversal
- Rate limiting
- IP blocking
- Custom rules

## Cảnh báo
⚠️ **ỨNG DỤNG NÀY CÓ CHỦ ĐÍCH CHỨA CÁC LỖ HỔNG BẢO MẬT**

Chỉ sử dụng trong môi trường:
- Học tập và nghiên cứu
- Penetration testing
- Security training
- Isolated lab environment

**KHÔNG BAO GIỜ** deploy lên production hoặc môi trường có thể truy cập từ internet công cộng.

## License
MIT License - For Educational Purposes Only
