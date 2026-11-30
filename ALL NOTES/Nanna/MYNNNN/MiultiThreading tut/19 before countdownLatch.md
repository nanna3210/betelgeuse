---
notion_page_id: 3f5db6aa-17a8-8132-900c-d52a1d7be56b
---
```java
  
public class CountDownLatcExample {  
    public static void main ( String[] args ) throws ExecutionException, InterruptedException {  
       ExecutorService executorService = Executors.newFixedThreadPool ( 3 );  
       Future < String > submit        = executorService.submit ( new DependantService () );  
       Future < String > submitTwo        = executorService.submit ( new DependantService () );  
       Future < String > submitThree        = executorService.submit ( new DependantService () );  
       submit.get ();  
       submitTwo.get ();  
       submitThree.get ();  
       System.out.println ("all dependant service finished starting main service"  );  
       executorService.shutdown ();  
    }  
  
  
}  
  
class DependantService implements Callable < String > {  
    @Override  
    public String call ( ) throws Exception {  
       System.out.println ("started " + Thread.currentThread ().getName ());  
       Thread.sleep ( 10000 );  
       return "ok nanna";  
    }  
} 
```