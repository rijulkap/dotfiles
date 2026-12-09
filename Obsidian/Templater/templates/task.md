<%*
const title = await tp.user.note.title(tp, await tp.user.note.name(tp, "Task title"));
-%>
---
created: "<% tp.date.now("YYYY-MM-DDTHH:mm:ssZ") %>"
date: "<% tp.date.now("YYYY-MM-DD") %>"
type: task
completed: false
tags: <% tp.user.note.tags(tp) %>
---

# <% title %>

## Description

## Actions

- [ ]
