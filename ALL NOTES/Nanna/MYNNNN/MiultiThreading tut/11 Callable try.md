---
notion_page_id: 3f5db6aa-17a8-81bd-a307-d2eb74f9d54a
---
```java 
  
public class MultithreadingFour {  
    public static void main ( String[] args ) {  
       System.out.println ("main thread is Running ");  
       ExecutorService executorService = Executors.newSingleThreadExecutor ();  
       executorService.submit ( new NannaCallable () );  
    }  
          
}  
  
class NannaCallable implements Callable < String > {  
    @Override  
    public String call ( ) throws Exception {  
       System.out.println ("name of the thread is  "+ Thread.currentThread ().getName ());  
       return "hey Man Whats going";  
    }  
}
```

```op
main thread is Running 
name of the thread is  pool-1-thread-1
```

