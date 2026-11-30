---
notion_page_id: 3f5db6aa-17a8-8167-804b-f4b4863420b7
---
creating a thread class 
```java
public class MyThread implements Runnable{  
    @Override  
    public void run ( ) {  
       System.out.println ("thread is Running ");  
       System.out.println (Thread.currentThread ().getName ());  
    }}
```


creating  object of thread class and  running it 
```java
public class MyMain {  
    public static void main ( String[] args ) {  
       MyThread myThread = new MyThread ();  
       myThread.run ();  
                
Thread nanna = new Thread ( myThread );  
       nanna.start ();  
           }  
}
```




```java 
o/p 
"C:\Users\Sai\Desktop\WORK\N\spring\SECURITY EMABRK\javaInterview\target\classes;C:\Users\Sai\.m2\repository\io\projectreactor\reactor-core\3.7.2\reactor-core-3.7.2.jar;C:\Users\Sai\.m2\repository\org\reactivestreams\reactive-streams\1.0.4\reactive-streams-1.0.4.jar" org.example.Thread.MyMain
thread is Running 
main
thread is Running 
Thread-0

```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

