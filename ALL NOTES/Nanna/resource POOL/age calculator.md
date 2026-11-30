---
notion_page_id: 3f5db6aa-17a8-8176-bec7-c9e2f413ef70
---

```java 
  
LocalDate bday = LocalDate.of ( 1991 , 12 , 23 );  
LocalDate today = LocalDate.now ();  
Period    between = Period.between ( bday , today );  
System.out.println (" You  are "+ between.getYears () + " years "+  
       + between.getMonths ()+ " months " + between.getDays () + " days OLD ");
```