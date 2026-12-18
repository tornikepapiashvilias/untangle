from app.pricing import flat_price

def handle_order(order):
    # legacy path, still used by app/main.py
    return {"order": order["id"], "price": flat_price(order)}
