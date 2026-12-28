# Written by the plan builder from .kirak/plan.json; change the plan, not this file.
"""Counters and balances by conditional update; transactions restarted on a lost race"""
MODEL = "plan"
NAME = "plan_counter"

from kirak.core.context import as_system
from kirak.core.exceptions import ValidationError

IN_PLACE_RETRIES = 3
TRANSACTION_RETRIES = 5


class LostRace(Exception):
    """Another request changed the counter first, and this transaction cannot see the new value."""


async def plan_counter(kirak, model, record_id, field, change):
    for _ in range(IN_PLACE_RETRIES):
        with as_system():
            rows = (await kirak.fetch(model, {"id": record_id})).get("data") or []
            if not rows:
                raise ValidationError(f"{model} {record_id} not found")
            current = rows[0].get(field)
            new = change(current)
            where = {"id": record_id, (f"{field}__is_null" if current is None else field): (True if current is None else current)}
            done = await kirak.update(model, where, {field: new})
        if (done.get("data") or {}).get("updated_count"):
            return new
    raise LostRace(f"{model}.{field} of {record_id}")


async def plan_atomic(kirak, work):
    if not kirak.db.dialect.supports_transactions:
        # Cloudflare D1 has no transactions: run the work once, its writes each commit. A lost
        # race is not run again, since the writes before it stay; plan_counter's in-place
        # retries already see the latest value here.
        try:
            return await work()
        except LostRace:
            raise ValidationError("Busy, please try again")
    for _ in range(TRANSACTION_RETRIES):
        try:
            return await kirak.transaction()(work)()
        except LostRace:
            continue
    raise ValidationError("Busy, please try again")


def register(kirak):
    async def counter(model, record_id, field, change):
        return await plan_counter(kirak, model, record_id, field, change)

    async def atomic(work):
        return await plan_atomic(kirak, work)

    kirak.app.state.plan_counter = counter
    kirak.app.state.plan_atomic = atomic
