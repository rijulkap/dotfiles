<%*
const title = await tp.user.note.title(tp, await tp.user.note.name(tp, "Note title"));
-%>
---
created: "<% tp.date.now("YYYY-MM-DDTHH:mm:ssZ") %>"
date: "<% tp.date.now("YYYY-MM-DD") %>"
type: note
tags: <% tp.user.note.tags(tp) %>
---

# <% title %>
