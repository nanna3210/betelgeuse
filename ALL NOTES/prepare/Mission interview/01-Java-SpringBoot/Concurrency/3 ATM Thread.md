---
notion_page_id: 3f5db6aa-17a8-811c-88c5-db282270032e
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