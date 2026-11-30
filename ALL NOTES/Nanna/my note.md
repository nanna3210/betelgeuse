---
notion_page_id: 3f5db6aa-17a8-81be-94ca-f20482f5ebdb
---
# create topic =========
 .\kafka-topics.bat --create --topic user-topic --bootstrap-server localhost:9092

## dao

first come jdbc then spring jdbc then spring dta jPA
spring data jpa uses spring jdbc 
spring data jpa is a high level API 
advantage of using spring data jpa is you can change data base technologies without any worry 

it manages sql queries as well as the object to table mappings 
JPA is the specification the actual implementation used is hibernate 


### what is an integration test how is different from unit test

**Scope**: Integration tests focus on verifying that different components of a system work correctly together. This can include interactions between classes, services, modules, or even external dependencies like databases, message queues, or external services.

**Isolation**: Integration tests are typically not isolated from external components. They often require real databases, services, or other components to be up and running. This makes them slower and potentially less predictable compared to unit tests.
**Unit Test**:

1. **Scope**: Unit tests focus on a single component or function in isolation. They verify the correctness of the individual units of code, such as methods or functions within a class or a small class in isolation.
2. **Isolation**: Unit tests are highly isolated from external dependencies. Mocking or stubbing external dependencies is common practice in unit testing to ensure that the test's behavior is solely related to the unit under test.
