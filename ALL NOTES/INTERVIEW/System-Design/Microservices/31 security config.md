---
notion_page_id: 3f5db6aa-17a8-81a6-9054-c0bc1719dc86
---
```java
  
@Configuration  
@EnableWebSecurity  
public class SecurityConfig {  
@Bean  
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {  
    http  
          .authorizeHttpRequests(authz -> authz  
                .requestMatchers("/admin").hasRole("ADMIN") // Only ADMIN can access /admin  
                .requestMatchers("/", "/hello").authenticated() // Require auth for / and /hello  
                .anyRequest().denyAll() // Deny all other requests  
          )  
          .formLogin(form -> form  
                .permitAll() // Allow everyone to access /login  
          )  
          .logout(logout -> logout  
                .permitAll() // Allow everyone to access /logout  
          );  
    return http.build();  
}  
    @Bean  
    public UserDetailsService userDetailsService() {  
       UserDetails user = User.withDefaultPasswordEncoder()  
             .username("user")  
             .password("password")  
             .roles("USER")  
             .build();  
       UserDetails admin = User.withDefaultPasswordEncoder()  
             .username("admin")  
             .password("admin123")  
             .roles("ADMIN")  
             .build();  
       return new InMemoryUserDetailsManager (user, admin);  
    }  
}
```




```java
@RestController  
public class HelloController {  
          
@GetMapping("/")  
    public String home() {  
       return "Welcome to the Spring Security REST API!";  
    }  
    @GetMapping("/hello")  
    public String hello() {  
       return "Hello, World! (Unsecured for now)";  
    }  
    @GetMapping("/admin")  
    public String admin() {  
       return "Admin access only (Unsecured for now)";  
    }  
    }
```