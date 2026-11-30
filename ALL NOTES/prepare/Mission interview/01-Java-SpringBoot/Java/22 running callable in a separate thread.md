---
notion_page_id: 3f5db6aa-17a8-81da-b8f6-e0156fd2640e
---


```java
  
public class SharedQueue implements Callable<String> {  
    @Override  
    public String call ( ) throws Exception {  
       System.out.println ( "Thread name " + Thread.currentThread ().getName () );  
       return "hello man" ;  
    }  
}
```

```java
public class ThreadExampleOne {  
    public static void main(String[] args) throws Exception {  
       SharedQueue nanna = new SharedQueue ();  
       ExecutorService executorService = Executors.newSingleThreadExecutor ();  
       Future < String > submit = executorService.submit ( nanna );  
       String s = submit.get ();  
       System.out.println (s);  
    }  
    }
```

to make it nonblockable 
we can do 
```java 
  
public class ThreadExampleOne {  
    public static void main(String[] args) throws Exception {  
       SharedQueue nanna = new SharedQueue ();  
       ExecutorService executorService = Executors.newSingleThreadExecutor ();  
          executorService.submit ( () -> {  
             try {  
                String call = nanna.call ();  
                System.out.println (call);  
             }  
             catch ( Exception x ) {  
                x.printStackTrace ();  
             }  
          } );  
       System.out.println("This prints immediately"); // runs right away  
       executorService.shutdown();  
                
         
}  
    }
```


you can use future task 
```java 
    public static void main(String[] args) throws Exception {  
       SharedQueue nanna = new SharedQueue ();  
       FutureTask task = new FutureTask ( nanna );  
       Thread      thread = new Thread ( ( ) -> task.run () );  
       thread.start ();  
       System.out.println (task.get ());  
    }  
    }
```



the Prefered way is 
```java 
  
    public static void main(String[] args) throws Exception {  
       SharedQueue nanna = new SharedQueue ();  
       CompletableFuture < String > stringCompletableFuture = CompletableFuture.supplyAsync ( ( ) -> {  
          try {  
             return nanna.call ();  
          }  
          catch ( Exception e ) {  
             throw new RuntimeException ( e );  
          }  
       } );  
       System.out.println (stringCompletableFuture.get ());  
    }  
    }
```

to make this above non blocking 
```java
SharedQueue nanna = new SharedQueue ();  
       CompletableFuture < Void > voidCompletableFuture = CompletableFuture.supplyAsync ( ( ) -> {  
          try {  
             return nanna.call ();  
          }  
          catch ( Exception e ) {  
             throw new RuntimeException ( e );  
          }  
       } ).thenApply ( ( x ) -> {  
          return x.toUpperCase ();  
       } ).thenAccept ( ( y ) -> {  
          System.out.println ( y );  
       } );  
       System.out.println("Main thread continues...");  
       voidCompletableFuture.join ();  
       }  
    }
```