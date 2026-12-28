# TODO app

Lets each person keep a private list of to-do items they can add, tick off and delete.

> Written by the plan builder from `.kirak/plan.json`. Change the plan, not this file.

## Models

### tasks

A to-do item a user keeps for themselves.

| Field | Type | Written by | Notes |
|---|---|---|---|
| title | string | client | required |
| done | boolean | client |  |
| owner | ref -> users | system | immutable |

- fetch: user (their own records)
- search: user (their own records)
- create: user (their own records)
- update: user (their own records)
- delete: user (their own records)


## Decisions

- What does the app store and who sees it? **Each user has a private list of tasks: a title and a done flag. Users see, change and delete only their own tasks.**
