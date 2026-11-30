---
notion_page_id: 3f5db6aa-17a8-814b-ab7b-e5b781fc4adf
---
```java
public class GooglePay extends  Thread{  
    private BankAccount bankAccount;  
    public GooglePay ( BankAccount bankAccount ) {  
       super("GooglePay-Thread");  
       this.bankAccount = bankAccount;  
    }  
    @Override  
    public void run ( ) {  
       bankAccount.deposit ( "Google Pay" , 1000 );  
  
       }  
    }
```