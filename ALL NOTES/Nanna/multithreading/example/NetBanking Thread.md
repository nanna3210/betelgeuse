---
notion_page_id: 3f5db6aa-17a8-8147-a258-d64499dc5d06
---
```java
  
public class Netbanking  extends  Thread{  
    private BankAccount bankAccount;  
    public Netbanking ( BankAccount bankAccount ) {  
       super("NetBanking-Thread");  
       this.bankAccount = bankAccount;  
    }  
    @Override  
    public void run ( ) {  
       bankAccount.withdraw ( " Netbanking ", 500 );  
  
       }  
    }
```