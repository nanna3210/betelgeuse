---
notion_page_id: 3f5db6aa-17a8-81bb-ba9f-fe5656864ab1
---
in testing srvice layers connection not closed properly which leads to memory leak  whicj=h graduallly consumes system memory, leading to **OutOfMemoryError** or system slowdown.


Spring manages database connections for you through connection pooling and the `@Autowired` DataSource