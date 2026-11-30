---
notion_page_id: 3f5db6aa-17a8-814f-a97e-f7cfadba2a38
---
String Memory allocation 


there are five different types of memory areas present in <mark style="background: #FFB86CA6;">JVM</mark> 

![memory.png](.assets/obsidian-1796022676920/prepare-java-Java-interview-files-Memory.png)

	String constant pool was present in method area till 1.6 version 
	
	from now on it is moved to heap area ! 

_String constant pool_

object will Store in Heap area  and object is created by using new keyword 
	String s1 = "HELLO";
	String s2 = "HELLO";

In these type of String declaration  the String is stored in String constant pool 
	these two statements are referring to one literal 
	to avoid space allocation ___because these two object s1 and s2 have same literal___ 
	 
in String constant pool **GARBAGE COLLECTION**  does not work  

____String s3 =  new String("HELLO");___

		in this above case two objects will be created one is in heap area  and other is in String constant pool 
		if we write 
		 String s3 =  new String("HELLO");
		 String s4 =  new String("HELLO");
		In this case 3 objects will be created two objects  in heap area and one object  in String constant pool : in SCP JVM will check whether there are any object present with the content "HELLO" if yes then the object will refer to that object and  

<mark style="background: #1EAC29E0;">STRING IMMUTABLE </mark>

String s1 = new String ("nanna"); 
s1.concat("java"); 

	 in this case this the s1 object will not change  rather JVM will create another object  with the value of 
	 "nanna java" in heap area 
	 and create a copy in String constnt pool  
	 this concept  is called immutability 
	 if i will print s1 it will give : "nanna"
	 if will write 
	 s1 = s1.concat("java"); 
	 then the O/P will be for printing s1 is : "nanna java"

__why String IMMUTABLE in nature __

		Immutable objects are more efficient in terms of memory and processing VM (Java Virtual Machine) can cache string literals and reuse them, which reduces memory consumption.
		Security: Strings are commonly used to store sensitive information such as passwords or encryption keys. By making strings immutable, Java ensures that once a string is created, its value cannot be modified
		
<mark style="background: #FFB8EBA6;">Although immutability has its advantages, it also means that every time a modification is made to a string (e.g., concatenation, substring), a new string object is created, which can impact memory usage in certain scenarios. To address this, Java provides the `StringBuilder` and `StringBuffer` classes, which are mutable alternatives specifically designed for efficient string concatenation and modification
</mark>		

	  
In Java, the String class is declared as `final`, which means it cannot be subclassed or extended. There are several reasons why the designers of Java made this decision:

	1. Immutability guarantee: As mentioned earlier, strings in Java are immutable. The final modifier on the String class reinforces this immutability guarantee. If the String class were not final, a subclass could potentially override methods and introduce mutable behavior, breaking the immutability contract and undermining the integrity of string operations.


_*== operator and .equals()*_

	.equals method in Object class
```java
public boolean equals(Object obj) {
  return (this == obj);
}

```
This code compares the objects by their reference using the `==` operator.
	"return (this == obj);"
 __<mark style="background: #BBFABBA6;">== operator is used for address or reference comparison .equals() used for address or reference comparison  BUT  ! .equals() method of String class is used for content comparison </mark>__
  


	
This statement will compare the reference of the current object (`this`) with the reference of the argument object (`obj`) using the `==` operator
[It returns true if the objects are the same instance, and false otherwise](https://www.knowprogram.com/java/equals-method-java/)

[Subclasses can override this method to provide their own equality logic based on the content of the object](https://www.knowprogram.com/java/equals-method-java/)

__String class overrides this .equals() and have implemented for the content comparison __




_Methods of String class_

		1- length (): It returns the length of the string12.
		2- charAt (int index): It returns the character at the specified index of the string.
		3 -concat (String str): It adds the specified string to the end of the existing string.
		4 -toUpperCase () and toLowerCase (): They convert the string into uppercase and lowercase letters respectively.
		5 - trim (): It removes the leading and trailing white spaces from the string.
		6-startsWith (String prefix) and endsWith (String suffix): They check whether the string starts or ends with the given prefix or suffix respectively.
		7 -equals (Object obj) and equalsIgnoreCase (String anotherString): They compare the string with another object or string for equality, either case-sensitive or case-insensitive.
		8 -substring (int beginIndex) and substring (int beginIndex, int endIndex): They return a part of the string starting from the given begin index or ending at the given end index.
		9 -replace (char oldChar, char newChar) and replace (CharSequence target, CharSequence replacement): They replace all occurrences of a character or a sequence of characters with a new character or a sequence of characters in the string
		10 -indexOf (int ch) and indexOf (String str): They return the index of the first occurrence of a character or a substring in the string, or -1 if not found