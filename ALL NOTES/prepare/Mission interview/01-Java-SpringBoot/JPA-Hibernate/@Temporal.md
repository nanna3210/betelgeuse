---
notion_page_id: 3f5db6aa-17a8-815c-a3ce-cd70844a95b7
---
@Temporal(TemporalType.DATE) explain what is this

Phind

The `@Temporal` annotation is used in Java Persistence API (JPA) to specify the precision of date and time fields in entity classes. It's part of the Java Persistence API and is used to define how date and time values are stored in the database. The `@Temporal` annotation is applied to fields of type `java.util.Date` or `java.util.Calendar` in your entity classes.

The `TemporalType` enum defines the precision of the date and time fields. The `TemporalType.DATE` value indicates that only the date part of the field should be considered, and the time part should be ignored. This means that when you save an entity to the database, only the date part of the field will be stored, and the time part will be set to the default value (usually midnight).

Here's a brief overview of the `TemporalType` values:

- `TemporalType.DATE`: Only the date part of the field is considered. The time part is ignored.
- `TemporalType.TIME`: Only the time part of the field is considered. The date part is ignored.
- `TemporalType.TIMESTAMP`: Both the date and time parts of the field are considered.

### Example Usage

Here's an example of how you might use the `@Temporal(TemporalType.DATE)` annotation in an entity class:

**if i dont mention  @Temporal(TemporalType.DATE)  
then what will happen**
If you do not specify the `@Temporal` annotation for a date or time field in your JPA entity, the default behavior depends on the JPA provider you are using and the specific field type. However, in most cases, without specifying `@Temporal`, the JPA provider will treat the field as a `TIMESTAMP` by default. This means that both the date and time parts of the field will be considered and stored in the database.

For fields of type `java.util.Date` or `java.util.Calendar`, if you do not use the `@Temporal` annotation, the JPA provider will typically store the full date and time information. This includes the year, month, day, hour, minute, second, and millisecond.