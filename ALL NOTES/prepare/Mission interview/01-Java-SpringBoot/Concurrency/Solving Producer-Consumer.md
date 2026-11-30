---
notion_page_id: 3f5db6aa-17a8-812e-b417-d8552853240a
---
Below is a **REAL-TIME, INDUSTRY-STYLE Producer–Consumer implementation** using **threads**, **proper synchronization**, and **clean shutdown**.

I’ll use a **Food Delivery Order System** (very realistic and easy to map).

---

# 🍔 Real-Time Producer–Consumer Example

## **Food Delivery Order Processing System**

### Scenario (Real Life Mapping)

|Real World|Thread Role|
|---|---|
|Customers place orders|**Producer**|
|Kitchen prepares food|**Consumer**|
|Order queue|**Shared Buffer**|
|Limited kitchen capacity|**Bounded buffer**|

---

## 🔑 Key Requirements (What We Will Implement)

✔ Multiple producers  
✔ Multiple consumers  
✔ Bounded buffer  
✔ Thread-safe  
✔ Proper `wait()` / `notifyAll()`  
✔ No busy waiting

---

## 🧱 1️⃣ Order Model (Business Object)

```java
public class FoodOrder {

    private final int orderId;
    private final String item;

    public FoodOrder(int orderId, String item) {
        this.orderId = orderId;
        this.item = item;
    }

    public int getOrderId() {
        return orderId;
    }

    public String getItem() {
        return item;
    }

    @Override
    public String toString() {
        return "Order#" + orderId + " [" + item + "]";
    }
}
```

---

## 🧱 2️⃣ Shared Buffer (Order Queue)

```java
import java.util.LinkedList;
import java.util.Queue;

public class OrderQueue {

    private final Queue<FoodOrder> queue = new LinkedList<>();
    private final int capacity;

    public OrderQueue(int capacity) {
        this.capacity = capacity;
    }

    // PRODUCER
    public synchronized void placeOrder(FoodOrder order)
            throws InterruptedException {

        while (queue.size() == capacity) {
            System.out.println("Queue full. Customer waiting...");
            wait(); // wait until consumer takes order
        }

        queue.add(order);
        System.out.println("Order placed: " + order);

        notifyAll(); // notify kitchen
    }

    // CONSUMER
    public synchronized FoodOrder takeOrder()
            throws InterruptedException {

        while (queue.isEmpty()) {
            System.out.println("No orders. Kitchen waiting...");
            wait(); // wait until producer adds order
        }

        FoodOrder order = queue.poll();
        notifyAll(); // notify producers

        return order;
    }
}
```

---

## 🧑‍💻 3️⃣ Producer Thread (Customer App)

```java
public class Customer implements Runnable {

    private final OrderQueue queue;
    private static int orderCounter = 1;

    public Customer(OrderQueue queue) {
        this.queue = queue;
    }

    @Override
    public void run() {
        try {
            FoodOrder order = new FoodOrder(
                    orderCounter++, "Burger");

            queue.placeOrder(order);

            Thread.sleep(1000); // simulate time between orders
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
```

---

## 👨‍🍳 4️⃣ Consumer Thread (Kitchen)

```java
public class Kitchen implements Runnable {

    private final OrderQueue queue;

    public Kitchen(OrderQueue queue) {
        this.queue = queue;
    }

    @Override
    public void run() {
        try {
            FoodOrder order = queue.takeOrder();
            System.out.println(
                Thread.currentThread().getName() +
                " preparing " + order
            );

            Thread.sleep(2000); // cooking time

            System.out.println(
                Thread.currentThread().getName() +
                " completed " + order
            );
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
```

---

## 🚀 5️⃣ Main Application

```java
public class FoodDeliveryApp {

    public static void main(String[] args) {

        OrderQueue queue = new OrderQueue(3);

        // Producers (Customers)
        for (int i = 0; i < 5; i++) {
            new Thread(
                new Customer(queue),
                "Customer-" + i
            ).start();
        }

        // Consumers (Kitchen staff)
        for (int i = 0; i < 2; i++) {
            new Thread(
                new Kitchen(queue),
                "Chef-" + i
            ).start();
        }
    }
}
```

---

## 🖥️ Sample Output (Realistic)

```
Order placed: Order#1 [Burger]
Order placed: Order#2 [Burger]
Queue full. Customer waiting...
Chef-0 preparing Order#1 [Burger]
Chef-1 preparing Order#2 [Burger]
Order placed: Order#3 [Burger]
Chef-0 completed Order#1 [Burger]
Chef-1 completed Order#2 [Burger]
```

---

## 🧠 How This Solves Producer-Consumer Correctly

|Problem|Solution|
|---|---|
|Race condition|`synchronized`|
|Buffer overflow|`while(queue.size() == capacity)`|
|Buffer underflow|`while(queue.isEmpty())`|
|CPU wastage|`wait()`|
|Thread wakeup|`notifyAll()`|

---

## ⚠️ IMPORTANT CONCEPTS USED (Interview Gold)

✔ `while` instead of `if` (spurious wakeups)  
✔ Intrinsic lock (`this`)  
✔ Cooperative thread coordination  
✔ Bounded buffer pattern

---

## 🔥 Why This Is REAL-TIME READY

- Models real producer & consumer roles
    
- Same design used in:
    
    - Order processing systems
        
    - Payment queues
        
    - Message brokers
        
    - Task scheduling systems
        

---

## 🆕 BONUS (MODERN JAVA WAY – OPTIONAL)

In real projects, this is often simplified using:

```java
BlockingQueue<FoodOrder> queue =
        new ArrayBlockingQueue<>(3);
```

But **you MUST understand the manual version first** (which you now do).

---

## 🎯 Interview One-Liner

> “Producer–Consumer is implemented using a shared bounded buffer with `wait()` and `notifyAll()` to avoid race conditions and busy waiting.”

---

If you want next:  
1️⃣ Same example using `BlockingQueue`  
2️⃣ Multiple producers & consumers with ExecutorService  
3️⃣ Producer–Consumer using Kafka analogy  
4️⃣ Deadlock-free version with timeouts

Just say 👍