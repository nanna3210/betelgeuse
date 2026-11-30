---
notion_page_id: 3f5db6aa-17a8-8188-ba3f-e532530b1095
---
```java
  
public class MultithreadingFour {  
    public static void main ( String[] args ) throws ExecutionException, InterruptedException {  
       System.out.println("Main thread is Running ");  
       ExecutorService executorService = Executors.newSingleThreadExecutor();  
    Callable<String> task  = () -> {  
          System.out.println("Worker thread started: " + Thread.currentThread().getName());  
          Thread.sleep(2000); // simulate 2 seconds of work  
          System.out.println("hey Man Whats going");  // 🔥 print immediately when done          return "Done ✅"; // still return something if needed  
       };  
       // ✅ Submit the Callable (runs on a separate thread)       Future<String> submit = executorService.submit(task);  
       // ✅ Main thread keeps doing work for 5 seconds       for (int i = 0; i < 5; i++) {  
          System.out.println("Main thread doing work: " + i);  
          Thread.sleep(1000); // simulate 1 second of work  
       }  
       // ✅ After main thread is done, print the Callable result (if not already printed)       System.out.println("Result from worker: " + submit.get());  
       executorService.shutdown();  
    }  
          
}
```
another way 
```java 
  
public class MultithreadingFour implements Callable<String> {  
    public static void main ( String[] args ) throws ExecutionException, InterruptedException {  
       System.out.println("Main thread is Running ");  
       ExecutorService executorService = Executors.newSingleThreadExecutor();  
       MultithreadingFour na = new MultithreadingFour ();  
                
// ✅ Submit the Callable (runs on a separate thread)       Future<String> submit = executorService.submit(na);  
       // ✅ Main thread keeps doing work for 5 seconds       for (int i = 0; i < 5; i++) {  
          System.out.println("Main thread doing work: " + i);  
          Thread.sleep(1000); // simulate 1 second of work  
       }  
       // ✅ After main thread is done, print the Callable result (if not already printed)       System.out.println("Result from worker: " + submit.get());  
       executorService.shutdown();  
    }  
    @Override  
    public String call ( ) throws Exception {  
       System.out.println("Worker thread started: " + Thread.currentThread().getName());  
       Thread.sleep(2000); // simulate 2 seconds of work  
       System.out.println("hey Man Whats going");  // 🔥 print immediately when done       return "Done ✅"; // still return something if needed  
    }  
}
```