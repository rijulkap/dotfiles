<%*
const meeting = await tp.user.note.name(tp, "Meeting name");
const title = await tp.user.note.title(tp, `${meeting} Meeting Notes - ${tp.date.now("YYYY-MM-DD")}`);
-%>
---
created: "<% tp.date.now("YYYY-MM-DDTHH:mm:ssZ") %>"
date: "<% tp.date.now("YYYY-MM-DD") %>"
type: meeting-note
tags: <% tp.user.note.tags(tp) %>
---

# <% title %>

## Notes

-

## Action Items

- [ ]
