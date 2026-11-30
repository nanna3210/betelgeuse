---
notion_page_id: 3f5db6aa-17a8-8105-8e92-df3e496ebaeb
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