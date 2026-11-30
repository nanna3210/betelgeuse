---
notion_page_id: 3f5db6aa-17a8-8111-80da-fc63a9cf78a8
---
```java
public class AtmThread extends  Thread{  
    private BankAccount bankAccount;  
    public AtmThread ( BankAccount bankAccount ) {  
       super("ATM-Thread");  
       this.bankAccount = bankAccount;  
    }  
    @Override  
    public void run ( ) {  
       bankAccount.withdraw ( "Atm",1000  );  
  
       }  
}
```