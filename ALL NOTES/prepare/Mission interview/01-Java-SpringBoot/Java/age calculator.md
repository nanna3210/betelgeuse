---
notion_page_id: 3f5db6aa-17a8-81bd-91f1-ed339f5becd1
---

```java 
  
LocalDate bday = LocalDate.of ( 1991 , 12 , 23 );  
LocalDate today = LocalDate.now ();  
Period    between = Period.between ( bday , today );  
System.out.println (" You  are "+ between.getYears () + " years "+  
       + between.getMonths ()+ " months " + between.getDays () + " days OLD ");
```