---
notion_page_id: 3f5db6aa-17a8-8164-b61f-cc8c5664d57b
---
Yes 👍, `Remote` is also a **marker interface** in Java.

Let me break it down for you:

---

### 🔹 What is `Remote`?

- `Remote` is a **marker interface** in the `java.rmi` (Remote Method Invocation) package.
    
- It **does not have any methods** (just like `Serializable` and `Cloneable`).
    
- It is used to **mark an object so that its methods can be invoked from another JVM** (Remote Method Invocation).
    

---

### 🔹 Why do we need it?

When you make a distributed application in Java using **RMI**, objects can be used remotely across JVMs. But not every object should be remotely accessible.

So Java uses the **marker interface `Remote`** to say:  
👉 "This object is allowed to be accessed remotely."

If a class implements `Remote`, then:

- It can be used as a **remote object**.
    
- All the methods that can be invoked remotely must declare `throws RemoteException`.
    

---

### 🔹 Example

```java
import java.rmi.Remote;
import java.rmi.RemoteException;

// Remote interface
public interface MyService extends Remote {
    String sayHello(String name) throws RemoteException;
}
```

Here:

- `MyService` extends `Remote` (marker interface).
    
- Now the JVM knows this object is meant to be called remotely.
    

---

### 🔹 Other Common Marker Interfaces

1. **Serializable** → Marks that the object can be serialized.
    
2. **Cloneable** → Marks that the object can be cloned using `Object.clone()`.
    
3. **Remote** → Marks that the object can be accessed remotely (RMI).
    

---

👉 So `Remote` is a **marker interface used in RMI**, just like `Serializable` in serialization.

Do you want me to also show you **how Remote + Serializable are used together** in distributed systems?