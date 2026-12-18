from app.pricing import flat_price

def handle_order(order, demand=None):
    return {"order": order["id"], "price": flat_price(order)}
