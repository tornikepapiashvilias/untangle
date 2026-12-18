from models.user import User
from db import get_conn

def login(username, password):
    conn = get_conn()
    row = conn.execute("SELECT id, password FROM users WHERE username = ?", (username,)).fetchone()
    if row and row[1] == password:
        return User(row[0], username)
    return None
