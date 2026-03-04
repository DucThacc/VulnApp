"""
VulnBookStore - Vulnerable Book Store Web Application
WARNING: This application contains intentional security vulnerabilities
for educational and testing purposes only.
"""

from flask import Flask, render_template, request, redirect, url_for, session, flash, jsonify
import mysql.connector
import os
from datetime import datetime, timedelta
import random
import string

app = Flask(__name__)

# Vulnerable: Hardcoded secret key
app.secret_key = os.environ.get('SECRET_KEY', 'insecure_secret_key_for_demo')

# Vulnerable: Debug mode enabled in production
app.config['DEBUG'] = True

# Database configuration
DB_CONFIG = {
    'host': os.environ.get('DB_HOST', 'db'),
    'user': os.environ.get('DB_USER', 'bookuser'),
    'password': os.environ.get('DB_PASSWORD', 'bookpass123'),
    'database': os.environ.get('DB_NAME', 'bookstore'),
    'charset': 'utf8mb4',
    'collation': 'utf8mb4_unicode_ci'
}

def get_db_connection():
    """Get database connection"""
    return mysql.connector.connect(**DB_CONFIG)

def execute_query(query, params=None, fetch=True):
    """Execute SQL query"""
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute(query, params or ())
        if fetch:
            result = cursor.fetchall()
            return result
        else:
            conn.commit()
            return cursor.lastrowid
    except Exception as e:
        print(f"Database error: {e}")
        return None
    finally:
        cursor.close()
        conn.close()

# ==================== VULNERABLE ROUTES ====================

@app.route('/')
def index():
    """Home page with featured books"""
    # Get featured books
    books = execute_query("SELECT b.*, c.name as category_name FROM books b LEFT JOIN categories c ON b.category_id = c.id ORDER BY b.created_at DESC LIMIT 9")
    
    # Get categories
    categories = execute_query("SELECT * FROM categories")
    
    return render_template('index.html', books=books, categories=categories)

@app.route('/search')
def search():
    """
    VULNERABILITY: SQL Injection
    The search query is vulnerable to SQL injection
    """
    query = request.args.get('q', '')
    category = request.args.get('category', '')
    
    if query:
        # VULNERABLE: Direct string concatenation in SQL query
        sql = f"SELECT b.*, c.name as category_name FROM books b LEFT JOIN categories c ON b.category_id = c.id WHERE b.title LIKE '%{query}%' OR b.author LIKE '%{query}%'"
        
        if category:
            sql += f" AND b.category_id = {category}"
        
        books = execute_query(sql)
    else:
        books = []
    
    categories = execute_query("SELECT * FROM categories")
    
    # VULNERABLE: Reflected XSS - query parameter not sanitized in template
    return render_template('search.html', books=books, query=query, categories=categories)

@app.route('/login', methods=['GET', 'POST'])
def login():
    """
    VULNERABILITY: SQL Injection + Weak Authentication
    Login form vulnerable to SQL injection
    """
    if request.method == 'POST':
        username = request.form.get('username')
        password = request.form.get('password')
        
        # VULNERABLE: SQL Injection in login
        query = f"SELECT * FROM users WHERE username = '{username}' AND password = '{password}'"
        users = execute_query(query)
        
        if users and len(users) > 0:
            user = users[0]
            # VULNERABLE: Predictable session ID
            session['user_id'] = user['id']
            session['username'] = user['username']
            session['role'] = user['role']
            session['logged_in'] = True
            
            # Update last login
            execute_query(f"UPDATE users SET last_login = NOW() WHERE id = {user['id']}", fetch=False)
            
            flash(f'Đăng nhập thành công! Chào mừng {user["username"]}', 'success')
            return redirect(url_for('index'))
        else:
            # VULNERABLE: Information disclosure
            flash('Tên đăng nhập hoặc mật khẩu không đúng!', 'danger')
    
    return render_template('login.html')

@app.route('/register', methods=['GET', 'POST'])
def register():
    """
    VULNERABILITY: Weak Password Policy + Plain Text Password Storage
    """
    if request.method == 'POST':
        username = request.form.get('username')
        password = request.form.get('password')  # VULNERABLE: No password strength check
        email = request.form.get('email')
        full_name = request.form.get('full_name')
        phone = request.form.get('phone', '')
        address = request.form.get('address', '')
        
        # VULNERABLE: Plain text password storage
        query = "INSERT INTO users (username, password, email, full_name, phone, address, role) VALUES (%s, %s, %s, %s, %s, %s, 'user')"
        
        try:
            execute_query(query, (username, password, email, full_name, phone, address), fetch=False)
            flash('Đăng ký thành công! Vui lòng đăng nhập.', 'success')
            return redirect(url_for('login'))
        except Exception as e:
            flash(f'Lỗi đăng ký: {str(e)}', 'danger')
    
    return render_template('register.html')

@app.route('/logout')
def logout():
    """Logout user"""
    session.clear()
    flash('Đã đăng xuất!', 'info')
    return redirect(url_for('index'))

@app.route('/book/<int:book_id>')
def book_detail(book_id):
    """
    VULNERABILITY: IDOR (Insecure Direct Object Reference)
    Anyone can access any book details
    """
    book = execute_query(f"SELECT b.*, c.name as category_name FROM books b LEFT JOIN categories c ON b.category_id = c.id WHERE b.id = {book_id}")
    
    if not book:
        flash('Sách không tồn tại!', 'danger')
        return redirect(url_for('index'))
    
    # Get reviews
    reviews = execute_query(f"SELECT r.*, u.username FROM reviews r JOIN users u ON r.user_id = u.id WHERE r.book_id = {book_id} ORDER BY r.created_at DESC")
    
    return render_template('book_detail.html', book=book[0], reviews=reviews)

@app.route('/book/<int:book_id>/review', methods=['POST'])
def add_review(book_id):
    """
    VULNERABILITY: Stored XSS
    Reviews are not sanitized and displayed directly
    """
    if 'user_id' not in session:
        flash('Vui lòng đăng nhập để đánh giá!', 'warning')
        return redirect(url_for('login'))
    
    rating = request.form.get('rating')
    comment = request.form.get('comment')  # VULNERABLE: No XSS protection
    
    query = "INSERT INTO reviews (book_id, user_id, rating, comment) VALUES (%s, %s, %s, %s)"
    execute_query(query, (book_id, session['user_id'], rating, comment), fetch=False)
    
    flash('Đánh giá của bạn đã được gửi!', 'success')
    return redirect(url_for('book_detail', book_id=book_id))

@app.route('/cart')
def cart():
    """View shopping cart"""
    if 'user_id' not in session:
        flash('Vui lòng đăng nhập!', 'warning')
        return redirect(url_for('login'))
    
    cart_items = execute_query("""
        SELECT c.*, b.title, b.author, b.price, b.image_url,
               (c.quantity * b.price) as subtotal
        FROM cart_items c
        JOIN books b ON c.book_id = b.id
        WHERE c.user_id = %s
    """, (session['user_id'],))
    
    total = sum(item['subtotal'] for item in cart_items) if cart_items else 0
    
    return render_template('cart.html', cart_items=cart_items, total=total)

@app.route('/cart/add/<int:book_id>', methods=['POST'])
def add_to_cart(book_id):
    """
    VULNERABILITY: CSRF (No CSRF Token Protection)
    Can be exploited via GET request
    """
    if 'user_id' not in session:
        return jsonify({'error': 'Not logged in'}), 401
    
    quantity = request.form.get('quantity', 1)
    
    # Check if item already in cart
    existing = execute_query("SELECT * FROM cart_items WHERE user_id = %s AND book_id = %s", (session['user_id'], book_id))
    
    if existing:
        # Update quantity
        execute_query("UPDATE cart_items SET quantity = quantity + %s WHERE user_id = %s AND book_id = %s", (quantity, session['user_id'], book_id), fetch=False)
    else:
        # Insert new item
        execute_query("INSERT INTO cart_items (user_id, book_id, quantity) VALUES (%s, %s, %s)", (session['user_id'], book_id, quantity), fetch=False)
    
    return jsonify({'success': True, 'message': 'Đã thêm vào giỏ hàng!'})

@app.route('/cart/remove/<int:item_id>')
def remove_from_cart(item_id):
    """
    VULNERABILITY: CSRF + IDOR
    Can remove any cart item, no verification
    """
    # VULNERABLE: No check if item belongs to current user
    execute_query(f"DELETE FROM cart_items WHERE id = {item_id}", fetch=False)
    flash('Đã xóa sản phẩm khỏi giỏ hàng!', 'success')
    return redirect(url_for('cart'))

@app.route('/checkout', methods=['GET', 'POST'])
def checkout():
    """Checkout and create order"""
    if 'user_id' not in session:
        flash('Vui lòng đăng nhập!', 'warning')
        return redirect(url_for('login'))
    
    if request.method == 'POST':
        # Get cart items
        cart_items = execute_query("""
            SELECT c.*, b.price
            FROM cart_items c
            JOIN books b ON c.book_id = b.id
            WHERE c.user_id = %s
        """, (session['user_id'],))
        
        if not cart_items:
            flash('Giỏ hàng trống!', 'warning')
            return redirect(url_for('cart'))
        
        # Calculate total
        total = sum(item['price'] * item['quantity'] for item in cart_items)
        
        # Get form data
        payment_method = request.form.get('payment_method')
        shipping_address = request.form.get('shipping_address')
        notes = request.form.get('notes', '')
        
        # Create order
        order_id = execute_query(
            "INSERT INTO orders (user_id, total_amount, status, payment_method, shipping_address, notes) VALUES (%s, %s, 'pending', %s, %s, %s)",
            (session['user_id'], total, payment_method, shipping_address, notes),
            fetch=False
        )
        
        # Add order items
        for item in cart_items:
            execute_query(
                "INSERT INTO order_items (order_id, book_id, quantity, price) VALUES (%s, %s, %s, %s)",
                (order_id, item['book_id'], item['quantity'], item['price']),
                fetch=False
            )
        
        # Clear cart
        execute_query("DELETE FROM cart_items WHERE user_id = %s", (session['user_id'],), fetch=False)
        
        flash(f'Đặt hàng thành công! Mã đơn hàng: {order_id}', 'success')
        return redirect(url_for('order_detail', order_id=order_id))
    
    # GET request
    cart_items = execute_query("""
        SELECT c.*, b.title, b.price, (c.quantity * b.price) as subtotal
        FROM cart_items c
        JOIN books b ON c.book_id = b.id
        WHERE c.user_id = %s
    """, (session['user_id'],))
    
    total = sum(item['subtotal'] for item in cart_items) if cart_items else 0
    
    user = execute_query("SELECT * FROM users WHERE id = %s", (session['user_id'],))[0]
    
    return render_template('checkout.html', cart_items=cart_items, total=total, user=user)

@app.route('/orders')
def orders():
    """View user orders"""
    if 'user_id' not in session:
        flash('Vui lòng đăng nhập!', 'warning')
        return redirect(url_for('login'))
    
    user_orders = execute_query("""
        SELECT * FROM orders
        WHERE user_id = %s
        ORDER BY created_at DESC
    """, (session['user_id'],))
    
    return render_template('orders.html', orders=user_orders)

@app.route('/order/<int:order_id>')
def order_detail(order_id):
    """
    VULNERABILITY: IDOR
    Anyone can view any order details by changing order_id
    """
    # VULNERABLE: No authorization check
    order = execute_query(f"SELECT o.*, u.username, u.email FROM orders o JOIN users u ON o.user_id = u.id WHERE o.id = {order_id}")
    
    if not order:
        flash('Đơn hàng không tồn tại!', 'danger')
        return redirect(url_for('orders'))
    
    order_items = execute_query(f"""
        SELECT oi.*, b.title, b.author, b.image_url
        FROM order_items oi
        JOIN books b ON oi.book_id = b.id
        WHERE oi.order_id = {order_id}
    """)
    
    return render_template('order_detail.html', order=order[0], order_items=order_items)

@app.route('/profile')
def profile():
    """View user profile"""
    if 'user_id' not in session:
        flash('Vui lòng đăng nhập!', 'warning')
        return redirect(url_for('login'))
    
    user = execute_query("SELECT * FROM users WHERE id = %s", (session['user_id'],))[0]
    return render_template('profile.html', user=user)

@app.route('/profile/edit', methods=['POST'])
def edit_profile():
    """
    VULNERABILITY: Mass Assignment + IDOR
    User can modify any field including role
    """
    if 'user_id' not in session:
        return jsonify({'error': 'Not logged in'}), 401
    
    # VULNERABLE: Can modify user_id parameter to edit other users
    user_id = request.form.get('user_id', session['user_id'])
    
    # VULNERABLE: Mass assignment - can set any field including 'role'
    full_name = request.form.get('full_name')
    email = request.form.get('email')
    phone = request.form.get('phone')
    address = request.form.get('address')
    role = request.form.get('role')  # VULNERABLE: Can elevate privileges
    
    if role:
        # VULNERABLE: No authorization check for role modification
        execute_query(
            f"UPDATE users SET full_name = '{full_name}', email = '{email}', phone = '{phone}', address = '{address}', role = '{role}' WHERE id = {user_id}",
            fetch=False
        )
    else:
        execute_query(
            f"UPDATE users SET full_name = '{full_name}', email = '{email}', phone = '{phone}', address = '{address}' WHERE id = {user_id}",
            fetch=False
        )
    
    flash('Cập nhật thông tin thành công!', 'success')
    return redirect(url_for('profile'))

# ==================== ADMIN ROUTES ====================

@app.route('/admin')
def admin_dashboard():
    """
    VULNERABILITY: Missing Access Control
    No proper authorization check
    """
    # VULNERABLE: Weak authorization check, can be bypassed
    if 'role' not in session or session.get('role') != 'admin':
        flash('Bạn không có quyền truy cập!', 'danger')
        return redirect(url_for('index'))
    
    # Get statistics
    stats = {
        'total_users': execute_query("SELECT COUNT(*) as count FROM users")[0]['count'],
        'total_books': execute_query("SELECT COUNT(*) as count FROM books")[0]['count'],
        'total_orders': execute_query("SELECT COUNT(*) as count FROM orders")[0]['count'],
        'total_revenue': execute_query("SELECT SUM(total_amount) as total FROM orders WHERE status != 'cancelled'")[0]['total'] or 0
    }
    
    # Recent orders
    recent_orders = execute_query("""
        SELECT o.*, u.username
        FROM orders o
        JOIN users u ON o.user_id = u.id
        ORDER BY o.created_at DESC
        LIMIT 10
    """)
    
    return render_template('admin/dashboard.html', stats=stats, recent_orders=recent_orders)

@app.route('/admin/books')
def admin_books():
    """Admin: Manage books"""
    if 'role' not in session or session.get('role') != 'admin':
        flash('Bạn không có quyền truy cập!', 'danger')
        return redirect(url_for('index'))
    
    books = execute_query("SELECT b.*, c.name as category_name FROM books b LEFT JOIN categories c ON b.category_id = c.id ORDER BY b.id DESC")
    categories = execute_query("SELECT * FROM categories")
    
    return render_template('admin/books.html', books=books, categories=categories)

@app.route('/admin/books/add', methods=['POST'])
def admin_add_book():
    """Admin: Add new book"""
    if 'role' not in session or session.get('role') != 'admin':
        return jsonify({'error': 'Unauthorized'}), 403
    
    title = request.form.get('title')
    author = request.form.get('author')
    description = request.form.get('description')
    price = request.form.get('price')
    category_id = request.form.get('category_id')
    isbn = request.form.get('isbn')
    publisher = request.form.get('publisher')
    publish_year = request.form.get('publish_year')
    stock_quantity = request.form.get('stock_quantity')
    image_url = request.form.get('image_url')
    
    execute_query("""
        INSERT INTO books (title, author, description, price, category_id, isbn, publisher, publish_year, stock_quantity, image_url)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
    """, (title, author, description, price, category_id, isbn, publisher, publish_year, stock_quantity, image_url), fetch=False)
    
    flash('Thêm sách thành công!', 'success')
    return redirect(url_for('admin_books'))

@app.route('/admin/books/edit/<int:book_id>', methods=['POST'])
def admin_edit_book(book_id):
    """Admin: Edit book"""
    if 'role' not in session or session.get('role') != 'admin':
        return jsonify({'error': 'Unauthorized'}), 403
    
    title = request.form.get('title')
    author = request.form.get('author')
    description = request.form.get('description')
    price = request.form.get('price')
    category_id = request.form.get('category_id')
    stock_quantity = request.form.get('stock_quantity')
    
    execute_query("""
        UPDATE books
        SET title = %s, author = %s, description = %s, price = %s, category_id = %s, stock_quantity = %s
        WHERE id = %s
    """, (title, author, description, price, category_id, stock_quantity, book_id), fetch=False)
    
    flash('Cập nhật sách thành công!', 'success')
    return redirect(url_for('admin_books'))

@app.route('/admin/books/delete/<int:book_id>')
def admin_delete_book(book_id):
    """
    VULNERABILITY: CSRF
    Delete action via GET request without CSRF protection
    """
    if 'role' not in session or session.get('role') != 'admin':
        flash('Bạn không có quyền truy cập!', 'danger')
        return redirect(url_for('index'))
    
    execute_query(f"DELETE FROM books WHERE id = {book_id}", fetch=False)
    flash('Xóa sách thành công!', 'success')
    return redirect(url_for('admin_books'))

@app.route('/admin/users')
def admin_users():
    """Admin: Manage users"""
    if 'role' not in session or session.get('role') != 'admin':
        flash('Bạn không có quyền truy cập!', 'danger')
        return redirect(url_for('index'))
    
    users = execute_query("SELECT * FROM users ORDER BY id DESC")
    return render_template('admin/users.html', users=users)

@app.route('/admin/orders')
def admin_orders():
    """Admin: Manage orders"""
    if 'role' not in session or session.get('role') != 'admin':
        flash('Bạn không có quyền truy cập!', 'danger')
        return redirect(url_for('index'))
    
    orders = execute_query("""
        SELECT o.*, u.username
        FROM orders o
        JOIN users u ON o.user_id = u.id
        ORDER BY o.created_at DESC
    """)
    
    return render_template('admin/orders.html', orders=orders)

@app.route('/admin/orders/update/<int:order_id>', methods=['POST'])
def admin_update_order(order_id):
    """Admin: Update order status"""
    if 'role' not in session or session.get('role') != 'admin':
        return jsonify({'error': 'Unauthorized'}), 403
    
    status = request.form.get('status')
    execute_query("UPDATE orders SET status = %s WHERE id = %s", (status, order_id), fetch=False)
    
    flash('Cập nhật trạng thái đơn hàng thành công!', 'success')
    return redirect(url_for('admin_orders'))

# ==================== API ENDPOINTS (for AJAX) ====================

@app.route('/api/books/<int:book_id>')
def api_get_book(book_id):
    """API: Get book details"""
    book = execute_query(f"SELECT * FROM books WHERE id = {book_id}")
    if book:
        return jsonify(book[0])
    return jsonify({'error': 'Book not found'}), 404

# Template filters
@app.template_filter('currency')
def currency_filter(value):
    """Format number as Vietnamese currency"""
    return f"{value:,.0f}đ"

# Error handlers
@app.errorhandler(404)
def not_found(error):
    return render_template('404.html'), 404

@app.errorhandler(500)
def internal_error(error):
    return render_template('500.html'), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
