---
notion_page_id: 3f5db6aa-17a8-81e1-ab59-d370e106a948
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