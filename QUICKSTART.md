# Quick Start Guide - VulnBookStore

## Khởi động nhanh (5 phút)

### Bước 1: Kiểm tra yêu cầu

```bash
# Kiểm tra Docker
docker --version
# Output: Docker version 20.x.x hoặc mới hơn

# Kiểm tra Docker Compose
docker-compose --version
# Output: docker-compose version 1.29.x hoặc mới hơn
```

### Bước 2: Clone và khởi động

```bash
# Di chuyển vào thư mục
cd VulnApp

# Khởi động tất cả services
docker-compose up -d

# Đợi ~30 giây để database khởi tạo xong
# Xem quá trình khởi động
docker-compose logs -f
```

### Bước 3: Truy cập ứng dụng

**Web Application (qua WAF - Protected):**
```
http://localhost:8080
```

**Web Application (Direct - Unprotected):**
```
http://localhost:5000
```

**phpMyAdmin (Database Management):**
```
http://localhost:9000
user: root
pass: rootpassword
```

**Tài khoản đăng nhập:**
- Admin: `admin` / `admin123`
- User: `user` / `user123`

### Bước 4: Test nhanh

```bash
# Test WAF status
curl http://localhost:8080/waf-status

# Test SQL Injection (should be blocked by WAF)
curl "http://localhost:8080/search?q=' OR '1'='1"

# Test direct (vulnerable)
curl "http://localhost:5000/search?q=' OR '1'='1"
```

## Các tính năng chính

### 1. Mua sách
1. Browse trang chủ: http://localhost:8080
2. Tìm kiếm sách
3. Xem chi tiết, thêm vào giỏ hàng
4. Checkout và đặt hàng

### 2. Admin Panel
1. Login với admin/admin123
2. Truy cập: http://localhost:8080/admin
3. Quản lý:
   - Sách (thêm, sửa, xóa)
   - Người dùng
   - Đơn hàng
   - Xem thống kê

### 3. Test lỗ hổng bảo mật

**SQL Injection:**
```
Tìm kiếm: ' OR '1'='1
Login: admin'-- / anything
```

**XSS:**
```
Tìm kiếm: <script>alert('XSS')</script>
Review: <img src=x onerror=alert('XSS')>
```

**IDOR:**
```
Truy cập: /order/1, /order/2, /order/3
```

**Privilege Escalation:**
```
Profile page -> Set role=admin
```

## Kiểm tra logs

```bash
# Web application logs
docker-compose logs web

# WAF logs
docker-compose logs waf

# Database logs
docker-compose logs db

# Real-time WAF protection logs
docker-compose exec waf tail -f /var/log/modsecurity/audit.log
```

## Testing Framework

### So sánh Direct vs WAF

```bash
# Via WAF (Protected - Port 8080)
echo "=== Testing with WAF Protection ==="
curl "http://localhost:8080/search?q=' OR '1'='1"
echo ""

# Direct (Vulnerable - Port 5000)
echo "=== Testing Direct Access (No WAF) ==="
curl "http://localhost:5000/search?q=' OR '1'='1"
```

**Expected:**
- WAF: HTTP 403 Forbidden hoặc blocked
- Direct: Trả về tất cả sách (vulnerable)

### Test Matrix

| Vulnerability | Endpoint | Payload | WAF Status | Direct Status |
|--------------|----------|---------|------------|---------------|
| SQL Injection | /search | ' OR '1'='1 | ❌ Blocked | ✅ Vulnerable |
| XSS Reflected | /search | \<script\>alert(1)\</script\> | ❌ Blocked | ✅ Vulnerable |
| XSS Stored | /book/1/review | \<script\>alert(1)\</script\> | ❌ Blocked | ✅ Vulnerable |
| IDOR | /order/1 | Access other orders | ⚠️ Allowed | ✅ Vulnerable |
| CSRF | /cart/remove/1 | GET request | ⚠️ Allowed | ✅ Vulnerable |
| Brute Force | /login | Multiple attempts | ❌ Rate Limited | ✅ No Limit |

## Common Commands

```bash
# Start
docker-compose up -d

# Stop
docker-compose down

# Restart một service
docker-compose restart web
docker-compose restart waf

# Rebuild
docker-compose build
docker-compose up -d --force-recreate

# View logs
docker-compose logs -f [service_name]

# Check status
docker-compose ps

# Clean up everything
docker-compose down -v --rmi all
```

## Troubleshooting

### Port already in use

```bash
# Windows: Tìm process dùng port
netstat -ano | findstr :8080

# Hoặc thay đổi port trong docker-compose.yml
ports:
  - "8081:80"  # Thay vì 8080:80
```

### Database connection error

```bash
# Restart database
docker-compose restart db

# Kiểm tra database status
docker-compose exec db mysql -u root -prootpassword -e "SELECT 1"
```

### WAF not working

```bash
# Check WAF logs
docker-compose logs waf

# Rebuild WAF
docker-compose build waf
docker-compose up -d waf

# Verify WAF is running
curl http://localhost:8080/waf-status
```

### Container won't start

```bash
# Check logs
docker-compose logs [service_name]

# Remove and recreate
docker-compose down
docker-compose up -d

# Full cleanup and restart
docker-compose down -v
docker-compose build --no-cache
docker-compose up -d
```

## Security Testing Workflow

### Phase 1: Recon (5 minutes)
```bash
# Check what's running
docker-compose ps

# Browse the application
google-chrome http://localhost:8080 &

# Check WAF status
curl http://localhost:8080/waf-status
```

### Phase 2: Vulnerability Discovery (15 minutes)
```bash
# Test SQL Injection
curl "http://localhost:5000/search?q=' OR '1'='1"

# Test XSS
curl "http://localhost:5000/search?q=<script>alert(1)</script>"

# Login bypass
curl -X POST http://localhost:5000/login \
  -d "username=admin'--&password=test"
```

### Phase 3: WAF Testing (15 minutes)
```bash
# Same tests via WAF
curl "http://localhost:8080/search?q=' OR '1'='1"

# Monitor in real-time (separate terminal)
docker-compose exec waf tail -f /var/log/modsecurity/audit.log
```

### Phase 4: Exploitation (30 minutes)
1. SQL Injection để extract data
2. XSS để steal cookies
3. IDOR để access other users' data
4. Privilege escalation để become admin
5. CSRF attacks

### Phase 5: Reporting
- Document findings
- Screenshot evidence
- Compare WAF effectiveness
- Create recommendations

## Integration with IDS/IPS

### Network Monitoring

```bash
# Capture traffic for analysis
tcpdump -i any -w vulnapp_traffic.pcap port 8080 or port 5000

# Monitor with Wireshark
wireshark &
```

### Log Integration

```bash
# Export WAF logs
docker-compose exec waf cat /var/log/modsecurity/audit.log > waf_logs.txt

# Export nginx access logs
docker-compose exec waf cat /var/log/nginx/access.log > nginx_logs.txt

# Can be imported to SIEM tools:
# - Splunk
# - ELK Stack
# - Graylog
```

### Snort/Suricata Integration

WAF logs có thể được parse bởi IDS/IPS:
- Attack patterns
- IP addresses
- Timestamps
- Severity levels

## Performance Testing

```bash
# Basic load test with ab (Apache Bench)
ab -n 1000 -c 10 http://localhost:8080/

# With SQLi payload
ab -n 100 -c 10 "http://localhost:8080/search?q=' OR '1'='1"

# Results show how many are blocked vs passed
```

## Educational Use Cases

### 1. Security Training
- Demonstrate OWASP Top 10
- Practice penetration testing
- Learn WAF evasion techniques

### 2. IDS/IPS Testing
- Generate malicious traffic
- Test detection rules
- Tune false positive rates

### 3. SIEM Integration
- Log aggregation
- Alert correlation
- Incident response practice

### 4. Blue Team Training
- Log analysis
- Incident detection
- Response procedures

### 5. Red Team Training
- Exploitation techniques
- WAF bypass methods
- Post-exploitation

## Next Steps

1. **Đọc tài liệu chi tiết:**
   - [INSTALLATION.md](INSTALLATION.md) - Hướng dẫn cài đặt đầy đủ
   - [VULNERABILITIES.md](VULNERABILITIES.md) - Chi tiết các lỗ hổng
   - [TESTING.md](TESTING.md) - Hướng dẫn test toàn diện
   - [PAYLOADS.md](PAYLOADS.md) - Danh sách payloads

2. **Thực hành:**
   - Test tất cả vulnerabilities
   - So sánh WAF vs Direct access
   - Thử bypass WAF
   - Document kết quả

3. **Tích hợp với hệ thống của bạn:**
   - Connect với IDS/IPS
   - Send logs to SIEM
   - Create custom detection rules
   - Automated testing

4. **Nâng cao:**
   - Modify WAF rules
   - Add new vulnerabilities
   - Create custom exploits
   - Build detection signatures

## Support & Documentation

- **README.md**: Overview và giới thiệu
- **INSTALLATION.md**: Cài đặt chi tiết cho Ubuntu Server
- **VULNERABILITIES.md**: Danh sách và phân tích lỗ hổng
- **TESTING.md**: Test cases và procedures
- **PAYLOADS.md**: Attack payloads để testing
- **QUICKSTART.md**: Bạn đang đọc file này!

## Safety Reminders

⚠️ **CẢNH BÁO QUAN TRỌNG**:

1. **CHỈ dùng trong môi trường isolated**
2. **KHÔNG expose ra internet**
3. **KHÔNG dùng passwords thật**
4. **KHÔNG deploy lên production**
5. **CHỈ cho mục đích học tập và nghiên cứu**

---

**Happy Hacking! (Ethically)** 🎓🔒🛡️
