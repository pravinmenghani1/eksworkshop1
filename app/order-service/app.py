from flask import Flask, jsonify, request
app = Flask(__name__)

orders = []

@app.route('/')
def home():
    return jsonify({"service": "order-service", "status": "running"})

@app.route('/orders', methods=['GET', 'POST'])
def handle_orders():
    if request.method == 'POST':
        order = request.get_json() or {}
        order['id'] = len(orders) + 1
        orders.append(order)
        return jsonify({"status": "created", "order": order})
    return jsonify(orders)

@app.route('/health')
def health():
    return jsonify({"status": "healthy"})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=80)
