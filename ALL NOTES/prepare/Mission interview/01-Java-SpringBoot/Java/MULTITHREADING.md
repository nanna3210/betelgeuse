---
notion_page_id: 3f5db6aa-17a8-81e3-b935-f73ab4971c5a
---

	 A process can have one or more threads that can execute concurrently within the process  A thread is a lightweight subunit of a process that can share the same memory space and resources of the parent process, allowing them to communicate and synchronize data easily
	 EXAMPLE
	 A web browser is a process that runs web pages and has multiple threads for rendering, networking, scripting, etc.
	 A word processor is a process that runs documents and has multiple threads for editing, formatting, printing, etc

#### context Switching 

		Context switching is performed by the operating system kernel, which decides when and how to switch between processes or threads
#### Thread dependency

	Thread dependency is a situation where one thread depends on the result or state of another thread to perform its task. Thread dependency can cause problems such as deadlock, starvation, or livelock if not handled properly


Threads can be created by using two mechanisms : 

1. Extending the Thread class 
2. Implementing the Runnable Interface

#### Thread Scheduler
	A thread scheduler is a component of the Java Virtual Machine (JVM) that decides which thread to run or execute and which thread to wait or suspend. A thread scheduler can choose a thread only if it is in the runnable state, meaning that it is ready to run but not necessarily running. However, if there are more than one thread in the runnable state, the thread scheduler can use different criteria or algorithms to select one of them and ignore the others

#### thread life Cycle
![m0upc.jpg](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-m0upc.jpg)
#### THREAD CLASS and methods
	Thread class methods are methods that are defined in the Thread class in Java. They are used to create, manage, and control the behavior of threads. Some of the common Thread class methods are:

![screenshot 2023-06-09 181744.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-Screenshot-2023-06-09-181744.png)

![screenshot 2023-06-09 181823.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-Screenshot-2023-06-09-181823.png)
##### start()
This method starts the execution of a thread by invoking its run() method. It can only be called once for a thread object. It creates a new thread of execution and registers it with the thread scheduler¹².

##### run()
This method contains the code that is executed by a thread. It can be overridden by subclasses of Thread or classes that implement Runnable interface. It can also be called directly, but then it will run in the current thread instead of a new thread

##### sleep(long millis)
This method causes the current thread to pause its execution for a specified amount of time (in milliseconds). It can be interrupted by another thread and throw an InterruptedException. It does not release any locks or monitors held by the thread.

##### join()
This method causes the current thread to wait until another thread (the one on which this method is called) finishes its execution. It can also take an optional timeout parameter (in milliseconds) to specify how long to wait. It can be interrupted by another thread and throw an InterruptedException.

##### interrupt()
This method interrupts a thread that is waiting, sleeping, or otherwise blocked. It sets an internal flag that can be checked by the interrupted thread using isInterrupted() or static interrupted() methods. It does not stop the execution of the thread, but rather gives it a chance to respond to the interruption

##### isAlive()
This method returns true if a thread is still running, false otherwise. A thread is alive from the time it is started until it completes its run() method or dies due to an exception

##### setName(String name) and getName()
These methods are used to set and get the name of a thread. A thread name is a string that can be useful for debugging or identification purposes. Every thread has a default name that can be changed using setName() method

##### setPriority(int priority) and getPriority()
These methods are used to set and get the priority of a thread. A thread priority is an integer value that ranges from 1 (lowest) to 10 (highest). The default priority is 5. A higher priority thread is more likely to be executed by the thread scheduler than a lower priority one, but this is not guaranteed.

##### currentThread()
This is a static method that returns a reference to the currently executing thread object. It can be used to access the properties or methods of the current thread



##### yield ()
The yield () method is a static method of the Thread class that causes the currently executing thread to temporarily pause and allow other threads of the same or higher priority to execute. The thread scheduler can ignore this hint or can take action also. The yield () method does not return any value.

##### JOIN()
In Java, the join () method is provided by the java.lang.Thread class that permits one thread to wait until another thread finishes its execution


![123.jpg](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-123.jpg)

#IMPORTANT 
#### wait(),notify() and notifyAll()

wait(), notify() and notifyAll() are methods of the Object class that are used for inter-thread communication. They allow threads to coordinate their actions by waiting and notifying each other about the changes in the shared data or resources. These methods can only be called within a synchronized block or method on the same object¹². Some of the features and differences of these methods are:

## wait()
- This method causes the current thread to wait until another thread invokes notify() or notifyAll() on the same object¹².
- This method releases the lock or monitor on the object and puts the thread in the waiting state¹².
- This method can be overloaded to take a timeout parameter (in milliseconds) that specifies how long to wait before waking up automatically¹².
- This method can be interrupted by another thread and throw an InterruptedException¹².

## notify()
- This method wakes up one single thread that is waiting on the same object¹².
- This method does not release the lock or monitor on the object until the current thread exits the synchronized block or method¹².
- This method does not guarantee which thread will be woken up, it depends on the OS implementation of thread scheduling¹².
- This method should be used when only one thread needs to be notified about a change in the shared data or resource¹².

## notifyAll()
- This method wakes up all the threads that are waiting on the same object¹².
- This method does not release the lock or monitor on the object until the current thread exits the synchronized block or method¹².
- This method does not guarantee which thread will run first after being woken up, it depends on the OS implementation of thread scheduling¹².
- This method should be used when all threads need to be notified about a change in the shared data or resource¹².


#### RUNNABLE INTERFACE 
	 this has a method run()


#### creating a thread in Java is by extending the Thread class
	creating a thread in Java is by extending the Thread class and overriding its run() method. The run() method contains the code that is executed by the thread. An instance of the subclass can then be created and started using the start() method. For example, a thread that prints “Hello World” five times could be written as follows:
```java
// A class that extends Thread class
class MyThread extends Thread {
  // Override the run() method
  public void run() {
    // Print "Hello World" five times
    for (int i = 0; i < 5; i++) {
      System.out.println("Hello World");
    }
  }
}

// A class that creates and starts an instance of MyThread
class Main {
  public static void main(String[] args) {
    // Create an instance of MyThread
    MyThread myThread = new MyThread();
    // Start the thread
    myThread.start();
  }
}

```

#### creating a thread in Java by implementing the Runnable interface
	creating a thread in Java is by implementing the Runnable interface and defining its run() method. The run() method contains the code that is executed by the thread. An instance of the class can then be passed as an argument to the Thread class constructor and started using the start() method. For example, a thread that prints “Hello World” five times could be written as follows:
```java
// A class that implements Runnable interface
class MyRunnable implements Runnable {
  // Define the run() method
  public void run() {
    // Print "Hello World" five times
    for (int i = 0; i < 5; i++) {
      System.out.println("Hello World");
    }
  }
}

// A class that creates and starts an instance of MyRunnable
class Main {
  public static void main(String[] args) {
    // Create an instance of MyRunnable
    MyRunnable myRunnable = new MyRunnable();
    // Create a Thread object with myRunnable as the target
    Thread myThread = new Thread(myRunnable);
    // Start the thread
    myThread.start();
  }
}

```



#IMPORTANT
> **#### Disadvantages of extending Thread class_**

- It limits the subclass from inheriting from any other class, as Java does not support multiple inheritance.
- It creates a tight coupling between the subclass and the Thread class, which reduces the reusability and flexibility of the code.


#### Constructor of thread
	A constructor of thread is a special method that is used to create and initialize a new instance of the Thread class. The Thread class provides several constructors that take different parameters to specify the properties and behavior of the thread. Some of the commonly used constructors of thread are:

- *Thread():* This constructor creates a new thread with a default name and priority, and no target object. The thread does not start until the start() method is invoked on it.
- *Thread(String name):* This constructor creates a new thread with a specified name and default priority, and no target object. The thread does not start until the start() method is invoked on it.
- *Thread(Runnable target):* This constructor creates a new thread with a default name and priority, and a specified target object that implements the Runnable interface. The thread does not start until the start() method is invoked on it. The run() method of the target object is executed by the thread.
- *Thread(Runnable target, String name):* This constructor creates a new thread with a specified name and priority, and a specified target object that implements the Runnable interface. The thread does not start until the start() method is invoked on it. The run() method of the target object is executed by the thread.
- *Thread(ThreadGroup group, String name):* This constructor creates a new thread with a specified name and priority, and no target object. The thread belongs to the specified thread group, which can be used to manage multiple threads as a unit. The thread does not start until the start() method is invoked on it.
- *Thread(ThreadGroup group, Runnable target):* This constructor creates a new thread with a default name and priority, and a specified target object that implements the Runnable interface. The thread belongs to the specified thread group, which can be used to manage multiple threads as a unit. The thread does not start until the start() method is invoked on it. The run() method of the target object is executed by the thread.
- *Thread(ThreadGroup group, Runnable target, String name):* This constructor creates a new thread with a specified name and priority, and a specified target object that implements the Runnable interface. The thread belongs to the specified thread group, which can be used to manage multiple threads as a unit. The thread does not start until the start() method is invoked on it. The run() method of the target object is executed by the thread.
- *Thread(ThreadGroup group, Runnable target, String name, long stackSize):* This constructor creates a new thread with a specified name and priority, and a specified target object that implements the Runnable interface. The thread belongs to the specified thread group, which can be used to manage multiple threads as a unit. The thread has a specified stack size, which determines how much memory is allocated for its execution. The stack size may affect the performance and compatibility of the thread. The thread does not start until the start() method is invoked on it. The run() method of the target object is executed by the thread.





#### daemon thread:

	A daemon thread is a kind of helper thread that works in the background to do some tasks that are not very important. For example, a daemon thread can clean up the memory or delete some files that are not needed anymore. A daemon thread does not stop the program from ending when the main thread or the user thread finishes its work. A daemon thread also stops working when the main thread or the user thread stops working
	An example of a daemon thread in Java is garbage collection
For example:
```java
Thread t = new Thread ();
t.setDaemon (true); // t is now a daemon thread

_______________________________________________________
Thread t = new Thread ();
System.out.println (t.isDaemon ()); // prints false by default
t.setDaemon (true);
System.out.println (t.isDaemon ()); // prints true





```




