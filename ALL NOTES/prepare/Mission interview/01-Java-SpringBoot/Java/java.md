---
notion_page_id: 3f5db6aa-17a8-81d7-aa21-e6a0db3a4b8d
---
```java
public class MemoryDemo {
    static int staticVar = 100; // Static variable
    final int constant = 50;    // Constant

    public void display() {
        int localVar = 10;       // Local variable
        MyObject obj = new MyObject(); // Object creation
        obj.value = 20;
    }

    public static void main(String[] args) {
        MemoryDemo demo = new MemoryDemo();
        demo.display();
        new Thread(() -> {
            int threadLocal = 30; // Thread-specific local variable
            System.out.println("Thread running with staticVar: " + staticVar);
        }).start();
    }
}

class MyObject {
    int value;
}
```

Memory Allocation Explanation:

1. Code Segment:
    - Where: Method Area (Metaspace).
    - What: Bytecode of MemoryDemo and MyObject class files after compilation.
2. Method Area (Metaspace):
    - Where: Non-heap memory.
    - What: Class metadata of MemoryDemo and MyObject, staticVar (100), and constant (50).
3. Heap Area:
    - Where: Heap memory.
    - What:
        - new MyObject() ka instance Eden mein allocate hoga.
        - obj.value = 20 bhi heap mein store hoga as part of the object.
        - Agar object long-lived hai, toh Old Gen mein shift ho sakta hai post-GC.
4. Data Segment:
    - Where: Method Area (part of Metaspace).
    - What: staticVar (100) aur constant (50) ki values.
5. PC Register/Program Counter:
    - Where: Thread-specific memory (for main thread and new Thread).
    - What: Address of current instruction (e.g., demo.display() call ya thread ka println).
6. Stack:
    - Where: Thread-specific stack.
    - What:
        - main thread ke stack mein: demo reference, localVar (10), aur obj reference.
        - New thread ke stack mein: threadLocal (30).
7. Thread Memory:
    - Where: Separate for main thread and new Thread.
    - What: Includes stack, PC register, and thread-specific context for each.
8. Thread Cache:
    - Where: Thread-specific, often CPU cache.
    - What: staticVar (100) ka cached value thread ke frequent access ke liye.
9. Metaspace:
    - Where: Non-heap memory.
    - What: Class metadata and runtime constant pool (e.g., string literals).
10. Eden:
    - Where: Heap (Young Generation).
    - What: Initial allocation of new MyObject().
11. PermGen:
    - Where: Not applicable (deprecated in Java 8), replaced by Metaspace.
12. S0 and S1:
    - Where: Heap (Young Generation).
    - What: Agar MyObject Eden se survive karta hai, toh S0 ya S1 mein move hoga.
13. Old Gen:
    - Where: Heap.
    - What: Agar MyObject multiple GC cycles se survive karta hai, toh yahan shift hoga.
14. Native Area:
    - Where: Outside JVM, managed by OS.
    - What: Agar program JNI ya native libraries use karta hai, toh wahan memory allocate hoga (yahan example mein nahi).