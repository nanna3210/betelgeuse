---
notion_page_id: 3f5db6aa-17a8-8195-81b5-d583b4a4325f
---
```java
public class BankAccount {  
    private int balance = 1000;  
      
    public synchronized void withdraw ( String channel , int amount ) {  
       System.out.println (channel + " is trying to withdraw the amount " + amount);  
       while ( amount > balance ) {  
          System.out.println (channel + " waiting due to the insufficient funds");  
          try {  
             wait ();  
          }  
          catch ( InterruptedException e ) {  
             throw new RuntimeException ( e );  
          }  
       }  
       balance -= amount;  
       System.out.println ( channel + " cmpleted Withdrawal and the balance is " + balance );  
                
}  
    public synchronized void deposit ( String channel , int amount ) {  
       System.out.println (channel + " is trying to deposit  the amount " + amount);  
       if ( amount > 0 ) {  
          System.out.println ("Processing the deposition ");  
          try {  
             Thread.sleep ( 3000 );  
          }  
          catch ( InterruptedException e ) {  
             throw new RuntimeException ( e );  
          }  
          balance +=  amount;  
          System.out.println ( channel + " completed , teh balance is " + balance );  
          notifyAll ();  
       }       else {  
          System.out.println (" invalid Amount ");  
       }    }}
```