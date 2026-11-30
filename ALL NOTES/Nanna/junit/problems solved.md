---
notion_page_id: 3f5db6aa-17a8-81d4-8bb8-d4044a89235e
---
in testing srvice layers connection not closed properly which leads to memory leak  whicj=h graduallly consumes system memory, leading to **OutOfMemoryError** or system slowdown.


Spring manages database connections for you through connection pooling and the `@Autowired` DataSource