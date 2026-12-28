# Written by the plan builder from .kirak/plan.json; change the plan, not this file.
"""Refuses changes to fields fixed at creation: owner"""
MODEL = 'tasks'
EVENT = "before_update"
NAME = 'tasks_immutable'

from kirak.core.exceptions import ValidationError

LOCKED = ['owner']


def register(kirak):
    @kirak.on(MODEL).hook(EVENT)
    def refuse_locked(payload):
        # Sync, so the refusal stops the update; it reads nothing, which a sync hook cannot.
        sent = [name for name in LOCKED if name in (payload.get("data") or {})]
        if sent:
            raise ValidationError(f"{', '.join(sent)} cannot be changed after creation")
        return payload
