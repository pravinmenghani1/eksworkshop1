from flask import Flask, jsonify
app = Flask(__name__)

products = [
    {"id": 1, "name": "iPhone 15 Pro", "category": "smartphone", "price": 999, "nft_price": "0.5 ETH"},
    {"id": 2, "name": "Samsung Galaxy S24", "category": "smartphone", "price": 899, "nft_price": "0.45 ETH"},
    {"id": 3, "name": "MacBook Pro M3", "category": "laptop", "price": 2499, "nft_price": "1.2 ETH"},
    {"id": 4, "name": "MacBook Air M2", "category": "laptop", "price": 1299, "nft_price": "0.65 ETH"},
    {"id": 5, "name": "ASUS ROG Strix G16", "category": "gaming-laptop", "price": 1899, "nft_price": "0.9 ETH"},
    {"id": 6, "name": "Dell Alienware m18", "category": "gaming-laptop", "price": 2799, "nft_price": "1.4 ETH"}
]

@app.route('/')
def home():
    return jsonify({"service": "product-service", "status": "running"})

@app.route('/products')
def get_products():
    return jsonify(products)

@app.route('/health')
def health():
    return jsonify({"status": "healthy"})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=80)
