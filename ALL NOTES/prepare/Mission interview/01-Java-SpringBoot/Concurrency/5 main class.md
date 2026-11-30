---
notion_page_id: 3f5db6aa-17a8-812c-9087-c0f6246d2529
---
```java
  
public class Main {  
    public static void main ( String[] args ) {  
       BankAccount account = new BankAccount ();  
        new AtmThread ( account ).start ();  
        new GooglePay ( account ).start ();  
        new Netbanking ( account ).start ();  
        }  
  
}
```