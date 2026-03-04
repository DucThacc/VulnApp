# Hướng dẫn cài đặt và triển khai VulnBookStore

## Yêu cầu hệ thống

### Ubuntu Server
- Ubuntu 20.04 LTS hoặc mới hơn
- RAM: Tối thiểu 4GB (khuyến nghị 8GB)
- Disk: 20GB trống
- CPU: 2 cores trở lên

### Phần mềm cần thiết
- Docker: 20.10 hoặc mới hơn
- Docker Compose: 1.29 hoặc mới hơn
- Git

## Bước 1: Cài đặt Docker và Docker Compose trên Ubuntu Server

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install dependencies
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common

# Add Docker GPG key
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# Add Docker repository
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Add current user to docker group
sudo usermod -aG docker $USER

# Verify installation
docker --version
docker-compose --version

# Logout and login again for group changes to take effect
```

## Bước 2: Clone repository

```bash
# Clone từ GitHub
git clone <repository-url> VulnApp
cd VulnApp

# Hoặc nếu đã có source, upload lên server
# Có thể dùng scp, rsync, hoặc git
```

## Bước 3: Cấu trúc thư mục

Đảm bảo cấu trúc thư mục như sau:

```
VulnApp/
├── app/
│   ├── templates/
│   ├── static/
│   ├── app.py
│   ├── requirements.txt
│   └── Dockerfile
├── waf/
│   ├── modsecurity/
│   ├── nginx.conf
│   └── Dockerfile
├── database/
│   └── init.sql
├── picture/          # Book images
├── docker-compose.yml
└── README.md
```

## Bước 4: Khởi động ứng dụng

```bash
# Build và start containers
docker-compose up -d

# Xem logs
docker-compose logs -f

# Kiểm tra status
docker-compose ps
```

## Bước 5: Truy cập ứng dụng

Sau khi containers khởi động thành công:

- **Web Application (qua WAF)**: http://<server-ip>:8080
- **Direct Web Access** (bypass WAF): http://<server-ip>:5000
- **phpMyAdmin**: http://<server-ip>:9000
- **WAF Status**: http://<server-ip>:8080/waf-status

### Tài khoản mặc định

**Admin:**
- Username: `admin`
- Password: `admin123`

**User thường:**
- Username: `user`
- Password: `user123`

**Test user:**
- Username: `testuser`
- Password: `password`

## Bước 6: Kiểm tra hệ thống

```bash
# Kiểm tra container đang chạy
docker-compose ps

# Kiểm tra logs của từng service
docker-compose logs web
docker-compose logs waf
docker-compose logs db

# Kiểm tra kết nối database
docker-compose exec db mysql -u bookuser -pbookpass123 bookstore -e "SELECT COUNT(*) FROM users;"

# Test WAF
curl http://localhost:8080/waf-status
```

## Bước 7: Dừng và xóa hệ thống

```bash
# Dừng containers
docker-compose down

# Dừng và xóa volumes (xóa data)
docker-compose down -v

# Xóa images
docker-compose down --rmi all -v
```

## Troubleshooting

### Container không khởi động

```bash
# Xem logs chi tiết
docker-compose logs <service-name>

# Rebuild container
docker-compose build --no-cache <service-name>
docker-compose up -d
```

### Lỗi kết nối database

```bash
# Restart database container
docker-compose restart db

# Kiểm tra database logs
docker-compose logs db

# Vào container database
docker-compose exec db bash
mysql -u root -prootpassword
```

### Port đã được sử dụng

```bash
# Kiểm tra port đang dùng
sudo netstat -tulpn | grep :<port>

# Thay đổi port trong docker-compose.yml
# Ví dụ: "8081:80" thay vì "8080:80"
```

### WAF không hoạt động

```bash
# Kiểm tra WAF container
docker-compose logs waf

# Restart WAF
docker-compose restart waf

# Test WAF
curl http://localhost:8080/waf-status
```

## Cấu hình nâng cao

### Thay đổi cấu hình WAF

Edit file `waf/modsecurity/modsecurity.conf` và `waf/modsecurity/rules/custom-rules.conf`

```bash
# Sau khi sửa, rebuild WAF container
docker-compose build waf
docker-compose up -d waf
```

### Thêm sách mới

1. Copy ảnh sách vào thư mục `picture/`
2. Đăng nhập admin panel: http://<server-ip>:8080/admin
3. Vào "Quản lý sách" -> "Thêm sách mới"

### Backup database

```bash
# Backup
docker-compose exec db mysqldump -u root -prootpassword bookstore > backup.sql

# Restore
docker-compose exec -T db mysql -u root -prootpassword bookstore < backup.sql
```

### Xem logs WAF

```bash
# Real-time WAF logs
docker-compose exec waf tail -f /var/log/nginx/modsec_access.log

# ModSecurity audit logs
docker-compose exec waf tail -f /var/log/modsecurity/audit.log
```

## Cấu hình Firewall (UFW)

```bash
# Enable firewall
sudo ufw enable

# Allow SSH
sudo ufw allow 22/tcp

# Allow Web ports
sudo ufw allow 8080/tcp
sudo ufw allow 9000/tcp

# Check status
sudo ufw status
```

## Monitoring

### Kiểm tra tài nguyên

```bash
# Docker stats
docker stats

# Disk usage
docker system df

# Container logs size
docker-compose logs --tail=100 | wc -l
```

### Automated restart on failure

Docker Compose đã được cấu hình với `restart: always` cho tất cả services.

## Production deployment notes

⚠️ **CẢNH BÁO**: Ứng dụng này CÓ CHỦ ĐÍCH chứa lỗ hổng bảo mật!

**KHÔNG BAO GIỜ** triển khai lên:
- Production environment
- Public internet
- Bất kỳ môi trường nào có thể truy cập từ bên ngoài

**CHỈ SỬ DỤNG** trong:
- Lab environment cô lập
- Private network
- Educational purposes
- Security research

## Next Steps

Sau khi cài đặt thành công:

1. Đọc `VULNERABILITIES.md` để hiểu các lỗ hổng
2. Đọc `TESTING.md` để biết cách test
3. Thử nghiệm WAF với các payloads trong `PAYLOADS.md`
4. Tích hợp với IDS/IPS của bạn
