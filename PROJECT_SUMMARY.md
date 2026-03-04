# PROJECT_SUMMARY.md

## Tổng Quan Dự Án

### Tên dự án
**VulnBookStore** - Hệ thống bán sách trực tuyến có lỗ hổng bảo mật tích hợp WAF

### Mục đích
Dự án này được xây dựng phục vụ đề tài: **"Thiết kế và triển khai hệ thống bảo vệ ứng dụng web thông minh tích hợp IDS/IPS và WAF"**

## Kiến trúc hệ thống

```
┌─────────────────────────────────────────────────────────────┐
│                        Internet/User                         │
└──────────────────────────┬──────────────────────────────────┘
                           │
                ┌──────────▼──────────┐
                │   Port 8080 (WAF)   │
                │  ModSecurity+NGINX  │
                │   + OWASP CRS       │
                └──────────┬──────────┘
                           │ Protected
                           │
                ┌──────────▼──────────┐        ┌──────────────┐
                │    Port 5000        │        │   Port 9000  │
                │   Flask Web App     │◄──────►│  phpMyAdmin  │
                │  (Vulnerable)       │        └──────────────┘
                └──────────┬──────────┘
                           │
                           │
                ┌──────────▼──────────┐
                │    MySQL 8.0        │
                │    Database         │
                └─────────────────────┘
```

## Các thành phần chính

### 1. Web Application (Flask)
- **Ngôn ngữ**: Python 3.11
- **Framework**: Flask 2.3
- **Database**: MySQL 8.0
- **Features**:
  - Trang chủ với danh sách sách
  - Tìm kiếm và lọc sách theo danh mục
  - Chi tiết sách với đánh giá
  - Giỏ hàng và checkout
  - Quản lý đơn hàng
  - Hệ thống đăng nhập/đăng ký
  - Admin panel đầy đủ
  - Profile management

### 2. Database (MySQL)
- **Tables**:
  - `users` - Người dùng (admin, user)
  - `books` - Sách
  - `categories` - Danh mục sách
  - `cart_items` - Giỏ hàng
  - `orders` - Đơn hàng
  - `order_items` - Chi tiết đơn hàng
  - `reviews` - Đánh giá sách

- **Sample Data**:
  - 3 users (1 admin, 2 users)
  - 8 categories
  - 9 books (based on provided images)
  - Sample orders and reviews

### 3. WAF (Web Application Firewall)
- **Platform**: NGINX + ModSecurity
- **Ruleset**: OWASP Core Rule Set (CRS)
- **Custom Rules**:
  - SQL Injection detection
  - XSS detection
  - Path traversal blocking
  - Command injection blocking
  - Rate limiting
  - Sensitive data leak detection

### 4. phpMyAdmin
- Web-based database management
- Direct database access for testing
- Visual query builder

## Lỗ hổng bảo mật được tích hợp

### OWASP Top 10 Coverage

1. **A01:2021 – Broken Access Control**
   - IDOR trong orders và cart
   - Missing authorization checks
   - Horizontal/vertical privilege escalation

2. **A02:2021 – Cryptographic Failures**
   - Plain text password storage
   - No password hashing
   - Passwords visible in admin panel

3. **A03:2021 – Injection**
   - SQL Injection trong search
   - SQL Injection trong login
   - SQL Injection trong category filter

4. **A04:2021 – Insecure Design**
   - No CSRF protection
   - Weak session management
   - Predictable session IDs

5. **A05:2021 – Security Misconfiguration**
   - Debug mode enabled
   - Hardcoded secrets
   - Verbose error messages
   - Directory listing

6. **A06:2021 – Vulnerable Components**
   - (Educational - not implemented với real CVEs)

7. **A07:2021 – Authentication Failures**
   - Weak password policy
   - No brute force protection
   - No account lockout
   - Plain text credentials

8. **A08:2021 – Data Integrity Failures**
   - Mass assignment vulnerability
   - No input validation
   - No integrity checks

9. **A09:2021 – Logging Failures**
   - No security event logging
   - No audit trail
   - Poor monitoring

10. **A10:2021 – SSRF**
    - (Not specifically implemented)

### Specific Vulnerabilities

#### SQL Injection
- **Location**: `/search`, `/login`
- **Type**: Error-based, Union-based, Time-based blind
- **Impact**: Data extraction, authentication bypass

#### Cross-Site Scripting (XSS)
- **Location**: `/search` (reflected), `/book/<id>/review` (stored)
- **Type**: Reflected XSS, Stored XSS
- **Impact**: Session hijacking, defacement, phishing

#### Insecure Direct Object References (IDOR)
- **Location**: `/order/<id>`, `/cart/remove/<id>`
- **Impact**: Access other users' data

#### Privilege Escalation
- **Location**: `/profile/edit`
- **Method**: Mass assignment via `role` parameter
- **Impact**: Normal user → Admin

#### CSRF
- **Location**: All state-changing operations
- **Impact**: Unwanted actions on behalf of victim

## Các tính năng WAF

### Protection Mechanisms

1. **SQL Injection Protection**
   - Pattern matching
   - Anomaly detection
   - Parameterized query enforcement

2. **XSS Protection**
   - Script tag detection
   - Event handler blocking
   - Encoding validation

3. **Rate Limiting**
   - Login attempts: 10/minute
   - General requests: Configurable

4. **Request Filtering**
   - Path traversal blocking
   - Command injection blocking
   - File upload restrictions

5. **Logging & Monitoring**
   - All requests logged
   - Attack attempts recorded
   - Anomaly scores tracked

### WAF Configuration

- **Anomaly Score Threshold**: 5
- **Paranoia Level**: 2
- **Blocking Mode**: On
- **Audit Logging**: Relevant Only

## Cấu trúc thư mục

```
VulnApp/
├── app/                          # Flask application
│   ├── templates/               # HTML templates
│   │   ├── base.html
│   │   ├── index.html
│   │   ├── login.html
│   │   ├── register.html
│   │   ├── search.html
│   │   ├── book_detail.html
│   │   ├── cart.html
│   │   ├── checkout.html
│   │   ├── orders.html
│   │   ├── order_detail.html
│   │   ├── profile.html
│   │   ├── 404.html
│   │   ├── 500.html
│   │   └── admin/
│   │       ├── dashboard.html
│   │       ├── books.html
│   │       ├── users.html
│   │       └── orders.html
│   ├── static/
│   │   └── images/
│   │       └── books/           # Book cover images
│   ├── app.py                   # Main application
│   ├── requirements.txt         # Python dependencies
│   └── Dockerfile              # App container config
├── waf/                         # WAF configuration
│   ├── modsecurity/
│   │   ├── modsecurity.conf    # ModSecurity config
│   │   └── rules/
│   │       └── custom-rules.conf
│   ├── nginx.conf              # NGINX config
│   └── Dockerfile              # WAF container config
├── database/
│   └── init.sql                # Database schema & seed data
├── picture/                     # Original book images
│   ├── nguoi_truyen_ky_uc.jpg
│   ├── phiasaunghicanx.jpg
│   ├── chilasachthoi.jpg
│   ├── songlungcuajesse.jpg
│   ├── HCMlichsu.jpg
│   └── ...
├── docker-compose.yml           # Container orchestration
├── .gitignore
├── README.md                    # Main documentation
├── QUICKSTART.md                # Quick start guide
├── INSTALLATION.md              # Detailed installation
├── VULNERABILITIES.md           # Vulnerability details
├── TESTING.md                   # Testing procedures
├── PAYLOADS.md                  # Attack payloads
├── PROJECT_SUMMARY.md           # This file
├── start.sh                     # Linux startup script
└── start.bat                    # Windows startup script
```

## Deployment

### Requirements
- Docker 20.10+
- Docker Compose 1.29+
- 4GB RAM minimum
- 20GB disk space
- Ubuntu Server 20.04+ (recommended)

### Quick Start
```bash
# Clone repository
git clone <repo-url> VulnApp
cd VulnApp

# Start services
docker-compose up -d

# Access
# Web (WAF): http://localhost:8080
# Web (Direct): http://localhost:5000
# phpMyAdmin: http://localhost:9000
```

### Ports
- **8080**: NGINX + ModSecurity WAF
- **5000**: Flask application (direct)
- **3306**: MySQL database
- **9000**: phpMyAdmin

## Testing & Validation

### Test Scenarios

1. **Functionality Testing**
   - User registration and login
   - Browse and search books
   - Add to cart and checkout
   - Admin operations

2. **Security Testing**
   - SQL Injection attacks
   - XSS exploitation
   - IDOR testing
   - Privilege escalation
   - CSRF attacks
   - Brute force attempts

3. **WAF Testing**
   - Attack detection rate
   - False positive rate
   - Performance impact
   - Bypass techniques

### Comparison Testing

| Test | Direct (5000) | Via WAF (8080) |
|------|--------------|----------------|
| SQL Injection | ✅ Vulnerable | ❌ Blocked |
| XSS | ✅ Vulnerable | ❌ Blocked |
| IDOR | ✅ Vulnerable | ⚠️ App-level issue |
| Brute Force | ✅ No limit | ❌ Rate limited |
| CSRF | ✅ Vulnerable | ⚠️ App-level issue |

## Use Cases

### 1. Security Training
- Demonstrate common vulnerabilities
- Practice exploitation techniques
- Learn secure coding principles
- Understand WAF functionality

### 2. IDS/IPS Testing
- Generate attack traffic
- Test detection rules
- Tune false positive rates
- Validate alert mechanisms

### 3. WAF Evaluation
- Compare different WAF solutions
- Test rule effectiveness
- Measure performance impact
- Evaluate bypass techniques

### 4. SIEM Integration
- Log aggregation
- Attack correlation
- Incident response practice
- Threat intelligence

### 5. Research & Development
- Vulnerability research
- WAF bypass techniques
- Defense mechanism development
- Attack pattern analysis

## Documentation

### Available Documents

1. **README.md** (500 lines)
   - Project overview
   - Feature list
   - Architecture
   - Getting started

2. **QUICKSTART.md** (450 lines)
   - 5-minute setup
   - Quick tests
   - Common commands
   - Troubleshooting

3. **INSTALLATION.md** (350 lines)
   - Detailed Ubuntu installation
   - Docker setup
   - Configuration options
   - Production notes

4. **VULNERABILITIES.md** (800 lines)
   - Complete vulnerability list
   - Exploitation methods
   - Code examples
   - Mitigation strategies

5. **TESTING.md** (900 lines)
   - Test procedures
   - Test cases
   - Automated testing
   - Result reporting

6. **PAYLOADS.md** (700 lines)
   - SQL Injection payloads
   - XSS payloads
   - Other attack vectors
   - Bypass techniques

7. **PROJECT_SUMMARY.md** (This file)
   - Complete project overview
   - Architecture details
   - Component breakdown

## Statistics

### Code Statistics
- **Python**: ~600 lines (app.py)
- **HTML Templates**: ~2,500 lines (15 files)
- **SQL**: ~250 lines (init.sql)
- **Configuration**: ~500 lines (nginx, modsecurity)
- **Documentation**: ~3,700 lines (7 markdown files)
- **Total**: ~7,550 lines

### Features
- **User Features**: 15+
  - Registration, Login, Browse, Search, Cart, Checkout, Orders, Profile, Reviews

- **Admin Features**: 10+
  - Dashboard, Manage Books, Manage Users, Manage Orders, Statistics

- **Vulnerabilities**: 20+
  - Covering OWASP Top 10

- **WAF Rules**: 30+
  - OWASP CRS + Custom rules

### Database
- **Tables**: 7
- **Sample Users**: 3
- **Sample Books**: 9
- **Sample Orders**: 2
- **Categories**: 8

## Performance

### Expected Performance
- **Response Time**: <100ms (without attacks)
- **WAF Overhead**: ~10-20ms
- **Concurrent Users**: 50+ (on minimal hardware)
- **Database**: Sub-second queries

### Resource Usage
- **Database**: ~200MB RAM
- **Web App**: ~150MB RAM
- **WAF**: ~100MB RAM
- **Total**: ~500MB RAM

## Security Notes

### ⚠️ CRITICAL WARNINGS

1. **NEVER deploy to production**
2. **NEVER expose to public internet**
3. **ALWAYS use in isolated environment**
4. **ONLY for educational purposes**
5. **Intentionally vulnerable by design**

### Safe Usage
- Use in isolated VM or container
- Private network only
- Lab environment
- Security training
- Research purposes

## Future Enhancements

### Potential Additions
1. More vulnerability types
2. API endpoints with vulnerabilities
3. GraphQL API
4. WebSocket vulnerabilities
5. File upload vulnerabilities
6. XML External Entity (XXE)
7. Server-Side Request Forgery (SSRF)
8. Insecure Deserialization
9. More complex attack chains
10. Advanced WAF bypass techniques

### IDS/IPS Integration
1. Snort rule generation
2. Suricata signatures
3. SIEM connectors
4. Automated testing framework
5. Performance benchmarking

## Credits & References

### Technologies Used
- Flask (Python web framework)
- MySQL (Database)
- NGINX (Web server)
- ModSecurity (WAF)
- OWASP Core Rule Set
- Docker & Docker Compose
- Bootstrap (UI framework)

### References
- OWASP Top 10: https://owasp.org/Top10/
- ModSecurity: https://modsecurity.org/
- CRS: https://coreruleset.org/
- Flask: https://flask.palletsprojects.com/

### Inspiration
- OWASP Juice Shop
- DVWA (Damn Vulnerable Web Application)
- WebGoat

## Contact & Support

### For Educational Use
This project is designed for:
- Security students
- Penetration testers
- Security researchers
- Blue team training
- Red team practice

### Disclaimer
This application is intentionally vulnerable and should NEVER be used in a production environment. The authors are not responsible for any misuse of this application.

## License

MIT License - For Educational Purposes Only

---

**Project Version**: 1.0  
**Last Updated**: 2024  
**Status**: Complete and Ready for Testing  

**Happy (Ethical) Hacking! 🎓🔒🛡️**
