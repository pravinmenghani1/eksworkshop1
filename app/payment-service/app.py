from flask import Flask, jsonify, request
app = Flask(__name__)

@app.route('/')
def home():
    return jsonify({"service": "payment-service", "status": "running", "accepts_nft": True})

@app.route('/process', methods=['POST'])
def process_payment():
    data = request.get_json() or {}
    payment_type = data.get('type', 'card')
    return jsonify({
        "status": "success",
        "payment_type": payment_type,
        "nft_supported": True,
        "message": f"Payment processed via {payment_type}"
    })

@app.route('/health')
def health():
    return jsonify({"status": "healthy"})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=80)
