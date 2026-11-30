---
notion_page_id: 3f5db6aa-17a8-81df-9471-c0151477862f
---
### **Event Listeners or Caches**

If you register event listeners or use caches that are not cleaned up or removed when no longer needed, they can hold onto references and prevent garbage collection.
```java 
@Service
public class MyService {
    private List<MyEventListener> listeners = new ArrayList<>();

    public void registerListener(MyEventListener listener) {
        listeners.add(listener); // Listeners never removed
    }
}

```