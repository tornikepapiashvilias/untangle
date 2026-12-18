BASE = 10.0

def flat_price(order):
    return BASE * order.get("qty", 1)
