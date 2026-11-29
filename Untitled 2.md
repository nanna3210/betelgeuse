---
title: "Untitled"
order: 5
type: database
---
```database
{
  "properties": [
    {
      "name": "Status",
      "type": "status",
      "options": [
        {
          "name": "Not started",
          "color": "gray"
        },
        {
          "name": "In progress",
          "color": "blue"
        },
        {
          "name": "Done",
          "color": "green"
        }
      ]
    },
    {
      "name": "Tags",
      "type": "multi_select",
      "options": []
    }
  ],
  "views": [
    {
      "id": "rf3poh5",
      "name": "Board",
      "type": "board",
      "groupBy": "Status"
    }
  ]
}
```
