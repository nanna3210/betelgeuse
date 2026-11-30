---
notion_page_id: 3f5db6aa-17a8-812c-aac9-dc870006be5c
---
✅ Exactly right — and here’s a **simple noob-friendly explanation** of what happened and why 👇

---

### 🕰️ Before Spring Boot 2.7 (Spring Security ≤ 5.6)

Developers used to configure Spring Security by **extending a class** called  
👉 `WebSecurityConfigurerAdapter`

Like this:

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig extends WebSecurityConfigurerAdapter {

    @Override
    protected void configure(HttpSecurity http) throws Exception {
        http
            .authorizeRequests()
                .anyRequest().authenticated()
            .and()
            .formLogin();
    }

    @Override
    protected void configure(AuthenticationManagerBuilder auth) throws Exception {
        auth
            .inMemoryAuthentication()
            .withUser("nanna").password("{noop}1234").roles("USER");
    }
}
```

### 🔍 What this did:

- `WebSecurityConfigurerAdapter` gave you **protected methods** (`configure(HttpSecurity)` and `configure(AuthenticationManagerBuilder)`)  
    to **customize security**.
    
- You could override them and tweak authentication, authorization, etc.
    

---

### ⚙️ From Spring Boot 2.7 (Spring Security 5.7+) onward

➡️ `WebSecurityConfigurerAdapter` is **deprecated** (and removed later).  
Now Spring recommends using **component-based (bean-based) configuration**.

New style:

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth
                .anyRequest().authenticated())
            .formLogin(withDefaults());
        return http.build();
    }

    @Bean
    public UserDetailsService userDetailsService() {
        UserDetails user = User.withUsername("nanna")
                .password("{noop}1234")
                .roles("USER")
                .build();
        return new InMemoryUserDetailsManager(user);
    }
}
```

---

### 🧠 Why Spring changed this

|Old Way (`WebSecurityConfigurerAdapter`)|New Way (Bean-based)|
|---|---|
|Inheritance-based|Composition-based|
|Override methods|Define beans|
|More rigid|More flexible, readable|
|Harder for auto-configuration|Works better with Spring Boot|

Basically — **no more extending classes**; you just **define beans** that Spring Security automatically picks up.

---

### 💡 TL;DR (Simple Note)

> 🧱 Before Spring 2.7 → use `extends WebSecurityConfigurerAdapter` and override `configure()`.  
> ⚙️ After Spring 2.7 → create `@Bean` of `SecurityFilterChain` and `UserDetailsService`.  
> 💪 New way = cleaner, more flexible, works better with Spring Boot auto config.

---

Would you like me to show how the **old `configure(HttpSecurity)` method** maps almost 1:1 to the **new `SecurityFilterChain` style**? (so you can easily convert old code to new)