---
notion_page_id: 3f5db6aa-17a8-814d-83c5-c640cf4ee3f7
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
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

