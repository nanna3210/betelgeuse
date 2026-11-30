---
notion_page_id: 3f5db6aa-17a8-8107-b31c-d7fe4035cd21
---

Garbage collection in Java is the process by which Java programs perform automatic memory management

	When Java programs run on the JVM, objects are created on the heap, which is a portion of memory dedicated to the program. Eventually, some objects will no longer be needed. The garbage collector finds these unused objects and deletes them to free up memory.


##### How Does Garbage Collection in Java works?

	Java garbage collection is an automatic process. Automatic garbage collection is the process of looking at heap memory, identifying which objects are in use and which are not, and deleting the unused objects

We can also request JVM to run Garbage Collector. There are two ways to do it : 

1. **Using** _**System.gc()**_ **method:** System class contain static method _gc()_ for requesting JVM to run Garbage Collector.
2. **Using** _**Runtime.getRuntime().gc()**_ **method:**  allows the application to interface with the JVM in which the application is running. Hence by using its gc() method, we can request JVM to run Garbage Collector.
3. #Finalization

- Just before destroying an object, Garbage Collector calls _finalize()_ method on the object to perform cleanup activities. Once _finalize()_ method completes, Garbage Collector destroys that object.