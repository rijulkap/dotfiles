---
type: dashboard
tags:
  - dashboard
---
# Vault Dashboard

## Open Task Notes
```dataview
TABLE WITHOUT ID
    file.link AS "Task",
    date AS "Created",
    file.etags AS "Tags"
FROM ""
WHERE type = "task" AND completed = false
SORT date ASC
```

## Latest Project Updates
```dataview
TABLE WITHOUT ID
    file.link AS "Update",
    project AS "Project",
    date AS "Date"
FROM ""
WHERE type = "update"
SORT date DESC, created DESC
LIMIT 10
```

## Recent Meetings
```dataview
TABLE WITHOUT ID
    file.link AS "Meeting",
    date AS "Date",
    file.etags AS "Tags"
FROM ""
WHERE type = "meeting-note"
SORT date DESC, created DESC
LIMIT 10
```

## Recent Notes
```dataview
TABLE WITHOUT ID
    file.link AS "Note",
    date AS "Date",
    file.etags AS "Tags"
FROM ""
WHERE type = "note"
AND file.path != this.file.path
SORT created DESC
LIMIT 10
```

## Recently Modified
```dataview
TABLE WITHOUT ID
    file.link AS "Note",
    type AS "Type",
    file.mtime AS "Modified"
FROM ""
WHERE type
AND file.path != this.file.path
SORT file.mtime DESC
LIMIT 10
```

## Project Overview
```dataview
TABLE WITHOUT ID
    project AS "Project",
    length(rows) AS "Updates",
    max(rows.date) AS "Last Update"
FROM ""
WHERE type = "update" AND project
GROUP BY project
SORT max(rows.date) DESC
```

## Completed Task Notes
```dataview
TABLE WITHOUT ID
    file.link AS "Task",
    date AS "Created"
FROM ""
WHERE type = "task" AND completed = true
SORT file.mtime DESC
LIMIT 10
```

## Vault Statistics
```dataview
TABLE WITHOUT ID
    type AS "Note Type",
    length(rows) AS "Count"
FROM ""
WHERE type
GROUP BY type
SORT length(rows) DESC
```
