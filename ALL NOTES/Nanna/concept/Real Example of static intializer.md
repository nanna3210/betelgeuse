---
notion_page_id: 3f5db6aa-17a8-81da-b31d-c47b29ae0a02
---
```java 

package com.example.payment.util;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.io.InputStream;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;
import java.util.Properties;

public class ErrorCodeMapper {
    private static final Logger logger = LoggerFactory.getLogger(ErrorCodeMapper.class);
    private static final Map<String, String> ERROR_CODE_MAPPINGS;

    // Static initializer to load error code mappings
    static {
        Map<String, String> tempMap = new HashMap<>();
        try (InputStream input = ErrorCodeMapper.class.getClassLoader().getResourceAsStream("error-codes.properties")) {
            if (input == null) {
                logger.error("Error codes file 'error-codes.properties' not found in classpath");
                ERROR_CODE_MAPPINGS = Collections.emptyMap();
            } else {
                Properties props = new Properties();
                props.load(input);
                for (String key : props.stringPropertyNames()) {
                    tempMap.put(key, props.getProperty(key));
                }
                ERROR_CODE_MAPPINGS = Collections.unmodifiableMap(tempMap); // Make read-only
            }
        } catch (IOException e) {
            logger.error("Failed to load error codes from properties file", e);
            ERROR_CODE_MAPPINGS = Collections.emptyMap();
        }
    }

    // Private constructor to prevent instantiation
    private ErrorCodeMapper() {
        throw new AssertionError("Utility class, cannot be instantiated");
    }

    // Public method to access the mappings
    public static String getErrorMessage(String errorCode) {
        return ERROR_CODE_MAPPINGS.getOrDefault(errorCode, "Unknown error code: " + errorCode);
    }
}
```