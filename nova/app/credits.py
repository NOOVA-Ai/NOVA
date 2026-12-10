"""رصيد مؤقت في الذاكرة. استبدله بـ Postgres/Redis قبل الإنتاج."""
from collections import defaultdict
from fastapi import HTTPException
from .config import settings

COST = {"chat": 1, "edu": 1, "exam": 3, "code": 2}
_bal: dict[str, int] = defaultdict(lambda: settings.free_credits)

def charge(user: str, kind: str) -> int:
    if _bal[user] < COST[kind]:
        raise HTTPException(402, "الرصيد خلص")
    _bal[user] -= COST[kind]
    return _bal[user]

def balance(user: str) -> int:
    return _bal[user]
