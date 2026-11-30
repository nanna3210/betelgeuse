---
notion_page_id: 3f5db6aa-17a8-817b-adfa-c4b39d0586e6
---
```java
  
public class ThreDExampeTwo {  
    public static void main ( String[] args ) {  
       Buffer buffer = new Buffer();  
       Thread producerThread = new Thread(new Producer(buffer), "Producer");  
       Thread consumerThread = new Thread(new Consumer(buffer), "Consumer");  
       producerThread.start();  
       consumerThread.start();  
    }  
          
}  
class Buffer {  
    private List < Integer > list = new ArrayList <> ();  
    public List < Integer > getList ( ) {  
       return list;  
    }  
    public void setList ( List < Integer > list ) {  
       this.list = list;  
    }  
    public void produce (int x ) throws InterruptedException {  
       synchronized ( list ) {  
          while ( list.size () == 1 ) { // ✅ use while, not if             list.wait ();           // ✅ wait on the same object you synchronized on          }  
          list.add ( x );  
          System.out.println ( Thread.currentThread ().getName () + " produced " + x );  
          list.notifyAll ();  
       }  
    }       // Consumer removes integers  
       public void consumes() throws InterruptedException {  
          synchronized (list) {  
             while (list.isEmpty()) {  
                list.wait();  
             }  
             Integer remove = list.remove(0);  
             System.out.println(Thread.currentThread().getName() + " consumed " + remove);  
             list.notifyAll();  
          }       }  
    }  
          
      
  
class Consumer implements  Runnable{  
    private Buffer buffer;  
    public Consumer ( Buffer buffer ) {  
       this.buffer = buffer;  
    }  
    @Override  
    public void run ( ) {  
       for (int i = 1; i <= 10; i++) {  
          try {  
             buffer.consumes();  
             Thread.sleep(1000); // simulate slower consumption  
          } catch (InterruptedException e) {  
             e.printStackTrace();  
          }  
       }  
    }  
}  
class Producer implements  Runnable{  
    private Buffer buffer;  
    public Producer ( Buffer buffer ) {  
       this.buffer = buffer;  
    }  
    @Override  
    public void run ( ) {  
       for (int i = 1; i <= 10; i++) {  
          try {  
             buffer.produce(i);  
             Thread.sleep(500); // simulate production delay  
          } catch (InterruptedException e) {  
             e.printStackTrace();  
          }  
       }  
    }  
}
```