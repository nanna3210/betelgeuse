---
notion_page_id: 3f5db6aa-17a8-8184-9f77-e1484775bd6d
---
<mark style="background: #1EAC29E0;">Generating Random Number in Java </mark>

##### - In Java, there is three-way to generate random numbers using the method and classes.

		1 - Using the Random Class
		2 - Using the ThreadLocalRandom Class
		3 - Using the ints() Method (in Java 8)
 Example 
		

``` java
	Random random = new Random (); 
                IntStream ints = random.ints ( 10 , 10, 20);

		//Parameter 1 = number of numbers to be generated  

	    //Parameter 2 = origin  

        //Parameter 3 = end number  
	ints.forEach ( System.out::println ); 

```
You can use 
the **Math.random()** Method 

<mark style="background: #ADCCFFA6;">UUID</mark>


	UUID stands for Universally Unique Identifier A UUID is 36 characters long unique number. It is also known as a Globally Unique Identifier (GUID). 
	Sure! In Java, you can use the java.util.UUID class to generate and work with Universally Unique 
Identifiers (UUIDs). Here's an example of generating a UUID: 

   ```java
   public class UUIDExample    

            {   

            public static void main(String[] args)    

            {   

            UUID uuid=UUID.randomUUID(); //Generates random UUID   

            System.out.println(uuid);   

            }   

```
Random number generation between 200 to 400



```java
public class RandomNumberExample2  
{  
public static void main( String args[] )   
{  
    int min = 200;  
    int max = 400;  
    //Generate random double value from 200 to 400   
        System.out.println("Random value of type double between "+min+" to "+max+ ":");  
        double a = Math.random()*(max-min+1)+min;   
        System.out.println(a);  
    //Generate random int value from 200 to 400   
    System.out.println("Random value of type int between "+min+" to "+max+ ":");  
    int b = (int)(Math.random()*(max-min+1)+min);  
    System.out.println(b);  
}  
}  
```
##### Equals and HashCode()

	Java Object class provides the two important methods to compare two objects in Java, i.e. equals() and hashCode() method.

The equals() method of the Object class compare the equality of two objects. The two objects will be equal if they share the same memory address

_Difference Between == Operator and equals() Method_

The major difference between the == operator and .equals() method is that one is an operator, and the other is the method. Both these == operators and equals() are used to compare objects to mark equality

_== is an operator that compares the memory or reference location of an object in the heap._

_.equal() is a method that compares the actual content of the object._

If a class does not override the equals method, then by default, it uses the equals(Object o) method of the closest parent class that has overridden this method

```java
	public class Test {
    public static void main(String[] args)
    {
        String s1 = "HELLO";
        String s2 = "HELLO";
        String s3 =  new String("HELLO");
 
        System.out.println(s1 == s2); // true
        System.out.println(s1 == s3); // false
        System.out.println(s1.equals(s2)); // true
        System.out.println(s1.equals(s3)); // true
    }
}
```
#### deep  cloning vs  shallow cloning 
Deep cloning and shallow cloning are two different techniques for creating a copy of an object.

_Deep cloning creates a copy of an object, including all of its properties, recursively. This means that if an object has nested objects, those nested objects will also be cloned.
	
_Shallow cloning only creates a shallow copy of an object. This means that only the direct properties of the object are copied. Any nested objects will not be cloned._

	
	Feature             deep Cloning            Shallow 
	___________________________________________________
	Cloning
	Complexity          More complex            Less 
	complex
	
	Reliability         More reliable           Less 
	reliable

		Use cases   
	
	When it is important to have a reliable copy of an object   -----------> deep cloning
	
	When it is less important to have a reliable copy of an object -----> shallow clonng 
	
	Here's an example of shallow cloning:
```java
  class Person implements Cloneable {
    private String name;
    private Address address;

    public Person(String name, Address address) {
        this.name = name;
        this.address = address;
    }

    public void setAddress(Address address) {
        this.address = address;
    }

    public Address getAddress() {
        return address;
    }

    @Override
    public Object clone() throws CloneNotSupportedException {
        return super.clone();
    }
}

class Address {
    private String city;

    public Address(String city) {
        this.city = city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getCity() {
        return city;
    }
}

public class ShallowCloneExample {
    public static void main(String[] args) throws CloneNotSupportedException {
        Address address = new Address("New York");
        Person person1 = new Person("John", address);

        Person person2 = (Person) person1.clone();

        System.out.println(person1.getAddress().getCity());  // Output: New York
        System.out.println(person2.getAddress().getCity());  // Output: New York

        address.setCity("London");

        System.out.println(person1.getAddress().getCity());  // Output: London
        System.out.println(person2.getAddress().getCity());  // Output: London
    }
}
```
_Here's an example of deep cloning:_
```java
class Person implements Cloneable {
    private String name;
    private Address address;

    public Person(String name, Address address) {
        this.name = name;
        this.address = address;
    }

    public void setAddress(Address address) {
        this.address = address;
    }

    public Address getAddress() {
        return address;
    }

    @Override
    public Object clone() throws CloneNotSupportedException {
        Person cloned = (Person) super.clone();
        cloned.address = (Address) address.clone();
        return cloned;
    }
}

class Address implements Cloneable {
    private String city;

    public Address(String city) {
        this.city = city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getCity() {
        return city;
    }

    @Override
    public Object clone() throws CloneNotSupportedException {
        return super.clone();
    }
}

public class DeepCloneExample {
    public static void main(String[] args) throws CloneNotSupportedException {
        Address address = new Address("New York");
        Person person1 = new Person("John", address);

       Person person2 = (Person) person1.clone();

        System.out.println(person1.getAddress().getCity());  // Output: New York
        System.out.println(person2.getAddress().getCity());  // Output: New York

        address.setCity("London");

        System.out.println(person1.getAddress().getCity());  // Output: New York
        System.out.println(person2.getAddress().getCity());  // Output: London
    }
}
```
_Java Program to Display Even Numbers From 1 to 100 using lambda expression_

```java

import java.util.stream.IntStream;

public class EvenNumbersLambdaExample {
    public static void main(String[] args) {
        IntStream.rangeClosed(1, 100)
                .filter(number -> number % 2 == 0)
                .forEach(System.out::println);
    }
}
```
_declare the predicate in separate line _


```java
	import java.util.function.IntPredicate;
	import java.util.stream.IntStream;

public class EvenNumbersLambdaExample {
    public static void main(String[] args) {
        IntPredicate evenNumberPredicate = number -> number % 2 == 0;

        IntStream.rangeClosed(1, 100)
                .filter(evenNumberPredicate)
                .forEach(System.out::println);
    }
}

```
__print in a line separating tab_

```java
	mport java.util.function.IntPredicate;
import java.util.stream.IntStream;

public class EvenNumbersLambdaExample {
    public static void main(String[] args) {
        IntPredicate evenNumberPredicate = number -> number % 2 == 0;

        StringBuilder result = new StringBuilder();

        IntStream.rangeClosed(1, 100)
                .filter(evenNumberPredicate)
                .forEach(number -> result.append(number).append("\t"));

        System.out.println(result.toString());
    }
}
```
_programme to reverse an array _
```java
public static void main ( String[] args ) {
        
        int[] arr = { 1 , 2 , 123 , 4 , 2 , 7 , 8 , 8 , 221 , 3 };
    
        int temp =0;
        int i = 0;
        int j = arr.length-1;
        while ( i<j  ){
            
            temp = arr[i];
            arr[i]= arr[j];
            arr[j]= temp;
            i++;
            j--;
        }
        for ( int k = 0 ; k <arr.length  ; k++ ) {
            System.out.print (arr[k]+"\t");
        }
        
    }
```

