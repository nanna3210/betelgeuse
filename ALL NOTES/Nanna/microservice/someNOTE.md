---
notion_page_id: 3f5db6aa-17a8-81b4-adf2-c21670d73f4c
---
In a Spring Boot microservice, you can retrieve data from cache using the caching support provided by the Spring Framework. Here are the general steps to achieve this:

**redis cache **
download redis 

	redis server.exe
	spring boot  with redis integration 
	<dependencies>
    <!-- Spring Boot Starter for Redis -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-redis</artifactId>
    </dependency>

    <!-- Add other dependencies as needed -->
	</dependencies>


JedisConnectionFactory connects to redis server 
redisTemplate needs JedisConnectionFactory
RedisTemplate class has hashoperation 

RedisTemplate class
The `JedisConnectionFactory` is a specific implementation of the `RedisConnectionFactory` interface in the Spring Data Redis framework. It is used to configure and create a connection to a Redis server using the Jedis library.

```java
@Configuration
@EnableRedisRepositories
public class RedisConfig {

    @Bean
    JedisConnectionFactory jedisConnectionFactory() {
        // create and configure the Redis standalone configuration
        RedisStandaloneConfiguration redisConfig = new RedisStandaloneConfiguration();
        redisConfig.setHostName("localhost");
        redisConfig.setPort(6379);
        redisConfig.setDatabase(0);
        redisConfig.setPassword(RedisPassword.of("password"));

        // create and configure the Jedis client configuration
        JedisClientConfiguration jedisConfig = JedisClientConfiguration.builder()
                .connectTimeout(Duration.ofSeconds(60)) // 60s connection timeout
                .useSsl() // enable SSL connection
                .build();

        // create and return the Jedis connection factory
        return new JedisConnectionFactory(redisConfig, jedisConfig);
    }

    @Bean
    public RedisTemplate<?, ?> redisTemplateJedis() {
        final RedisTemplate<byte[], byte[]> template = new RedisTemplate<>();
        template.setConnectionFactory(jedisConnectionFactory());
        template.setValueSerializer(new Jackson2JsonRedisSerializer<Object>(Object.class));
        return template;
    }
}

```

redis cache   ->> fallback method  data from DB 
Hystrix 
![screenshot 2023-12-11 043127.png](.assets/obsidian-1796022676920/prepare-microservice-files-Screenshot-2023-12-11-043127.png)
![screenshot 2023-12-11 043200.png](.assets/obsidian-1796022676920/prepare-microservice-files-Screenshot-2023-12-11-043200.png)


***APCHE KAFKA ***

EVENT driven microservice 


config server
dependency -> server , client 
bootstrap.yaml 
application.yaml
