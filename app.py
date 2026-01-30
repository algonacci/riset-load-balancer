from flask import Flask, jsonify
import socket
import os
from datetime import datetime

app = Flask(__name__)

@app.route('/')
def hello():
    server_id = socket.gethostname()
    port = os.environ.get('PORT', '8901')

    return jsonify({
        'status': 'success',
        'message': f'Response from Backend: {server_id} 🚀',
        'server_id': server_id,
        'hostname': socket.getfqdn(),
        'port': port,
        'timestamp': datetime.now().isoformat(),
        'load_balancer_test': 'riset-load-balancer-apps'
    })

@app.route('/health')
def health():
    return jsonify({
        'status': 'healthy',
        'server_id': socket.gethostname(),
        'port': os.environ.get('PORT', '8901'),
        'timestamp': datetime.now().isoformat()
    })

@app.route('/info')
def info():
    return jsonify({
        'server_id': socket.gethostname(),
        'hostname': socket.getfqdn(),
        'port': os.environ.get('PORT', '8901'),
        'ip_address': socket.gethostbyname(socket.gethostname()),
        'timestamp': datetime.now().isoformat(),
        'environment': os.environ.get('APP_ENV', 'production')
    })

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 8901))
    app.run(host='0.0.0.0', port=port)