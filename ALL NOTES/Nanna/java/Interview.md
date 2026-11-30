---
notion_page_id: 3f5db6aa-17a8-8132-87fa-f76137929856
---
Runnable Interface 
In Java, the `Runnable` interface is part of the `java.lang` package and is used for defining a task that can be executed by a thread. The `Runnable` interface represents a contract for any class whose instances are intended to be executed by a thread. The class must define a method called `run` that takes no parameters and has no return value.

Using the `Runnable` interface is a common way to create multithreaded applications in Java, providing a more flexible alternative to directly extending the `Thread` class. It allows for better separation of concerns by separating the task to be executed from the thread management.