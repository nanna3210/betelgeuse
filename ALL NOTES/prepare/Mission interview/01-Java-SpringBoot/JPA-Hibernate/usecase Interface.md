---
notion_page_id: 3f5db6aa-17a8-818b-8859-d35c012fd0b9
---
use of static method private and default Method Example
```java 
package funda;  
  
public interface Payble {  
  
    void play();  
      
    public static final int x= 10;  
  
    default  void methodXDefault(){  
       nannaDash ();  
       System.out.println ("nanna dash");  
    }  
    static void methodYStatic() {  
       System.out.println ("Hello guys");  
    }  
    static  void methodStaticPrivate() {  
       System.out.println ("hello nanna ");  
    }  
    private void nannaDash(){  
       System.out.println ("nanna bhai private ");  
    }  
      
    static void paymentProcess(PayMentDetails details ) {  
       if ( details.getAmount <0 ){  
          throw new IllegalArgumentException ( "amount Should Not be less then Zero " );  
       }  
    }  
      
}
```