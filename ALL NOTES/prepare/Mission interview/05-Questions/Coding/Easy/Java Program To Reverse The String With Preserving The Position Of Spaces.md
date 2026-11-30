---
notion_page_id: 3f5db6aa-17a8-81b7-b3d6-ea6cf8bf0339
---
```java
      
    public static void main ( String[] args ) {  
       String s = "I Am Not String";  
       String res = reversingStringIntactingSpace ( s );  
       System.out.println (res);  
          
    }  
    private static String reversingStringIntactingSpace ( String s ) {  
       char[] charArray = s.toCharArray ();  
       char[] resArray = new char[ charArray.length ];  
       for ( int i = 0 ; i < charArray.length  ; i++ ) {  
          if ( charArray[ i ] == ' ' ) {  
             resArray[ i ] = ' ';  
          }       }       int j = charArray.length - 1;  
       for ( int i = 0 ; i < charArray.length  ; i++ ) {  
          if ( charArray[ i ] != ' ' ) {  
             if ( resArray[ j ] == ' ' ) {  
                j--;  
             }             resArray[ j ] = charArray[ i ];  
             j--;  
          }       }       System.out.println (Arrays.toString ( resArray ));  
       System.out.println (Arrays.toString ( charArray ));  
       return new String ( resArray );  
           }  
    }
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

