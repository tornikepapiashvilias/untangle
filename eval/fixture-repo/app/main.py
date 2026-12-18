from app.handlers.old_handler import handle_order
from app.auth import login

def run(order, user, pw):
    if not login(user, pw):
        raise PermissionError("bad login")
    return handle_order(order)
