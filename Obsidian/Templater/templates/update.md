<%*
const project = await tp.user.note.project(tp);
const title = await tp.user.note.title(tp, `Update - ${project} - ${tp.date.now("YYYY-MM-DD")}`);
-%>
---
created: "<% tp.date.now("YYYY-MM-DDTHH:mm:ssZ") %>"
date: "<% tp.date.now("YYYY-MM-DD") %>"
type: update
project: <% JSON.stringify(project) %>
tags: <% tp.user.note.tags(tp) %>
---

# <% title %>

## Summary

## Progress

## Decisions

## Issues

## Next steps

- [ ]
