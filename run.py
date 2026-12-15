"""Uygulamayi baslatir:  python run.py"""
from app import create_app

app = create_app()

if __name__ == "__main__":
    # Swagger arayuzu: http://localhost:5000/apidocs/
    app.run(host="0.0.0.0", port=5000, debug=True)
