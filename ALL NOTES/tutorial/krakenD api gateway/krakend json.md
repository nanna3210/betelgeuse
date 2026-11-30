---
notion_page_id: 3f5db6aa-17a8-8148-a875-e8c0012d8ac2
---
```json
{

  "$schema": "https://www.krakend.io/schema/v3.json",

  "version": 3,

  "name": "Spring Boot Microservices Gateway",

  "timeout": "3000ms",

  "cache_ttl": "300s",

  "port": 8080,

  "extra_config": {

    "telemetry/metrics": {

      "collection_time": "60s",

      "listen_address": ":8090"

    },

    "telemetry/logging": {

      "level": "INFO",

      "prefix": "[KRAKEND]",

      "syslog": false,

      "stdout": true,

      "format": "default"

    },

    "telemetry/opencensus": {

      "sample_rate": 100,

      "reporting_period": 1,

      "exporters": {

        "prometheus": {

          "port": 9091,

          "namespace": "krakend",

          "tag_host": false,

          "tag_path": true,

          "tag_method": true,

          "tag_statuscode": false

        }

      }

    }

  },

  "endpoints": [

    {

      "endpoint": "/api/users/{id}",

      "method": "GET",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/users/{id}",

          "encoding": "json",

          "method": "GET",

          "host": ["http://user-service:8081"],

          "sd": "static"

        }

      ],

      "extra_config": {

        "qos/ratelimit/router": {

          "max_rate": 100,

          "client_max_rate": 10,

          "strategy": "ip"

        }

      }

    },

    {

      "endpoint": "/api/users",

      "method": "GET",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/users",

          "encoding": "json",

          "method": "GET",

          "host": ["http://user-service:8081"],

          "sd": "static"

        }

      ],

      "extra_config": {

        "qos/http-cache": {

          "shared": true

        }

      }

    },

    {

      "endpoint": "/api/users",

      "method": "POST",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/users",

          "encoding": "json",

          "method": "POST",

          "host": ["http://user-service:8081"],

          "sd": "static"

        }

      ],

      "extra_config": {

        "qos/ratelimit/router": {

          "max_rate": 50,

          "client_max_rate": 5

        }

      }

    },

    {

      "endpoint": "/api/orders/{id}",

      "method": "GET",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/orders/{id}",

          "encoding": "json",

          "method": "GET",

          "host": ["http://order-service:8082"],

          "sd": "static"

        }

      ],

      "extra_config": {

        "qos/circuit-breaker": {

          "interval": 60,

          "timeout": 10,

          "max_errors": 5,

          "log_status_change": true

        }

      }

    },

    {

      "endpoint": "/api/orders",

      "method": "GET",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/orders",

          "encoding": "json",

          "method": "GET",

          "host": ["http://order-service:8082"],

          "sd": "static"

        }

      ]

    },

    {

      "endpoint": "/api/orders",

      "method": "POST",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/orders",

          "encoding": "json",

          "method": "POST",

          "host": ["http://order-service:8082"],

          "sd": "static"

        }

      ],

      "extra_config": {

        "qos/ratelimit/router": {

          "max_rate": 100,

          "client_max_rate": 10

        }

      }

    },

    {

      "endpoint": "/api/products",

      "method": "GET",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/products",

          "encoding": "json",

          "method": "GET",

          "host": ["http://product-service:8083"],

          "sd": "static"

        }

      ],

      "extra_config": {

        "qos/http-cache": {

          "shared": true

        }

      }

    },

    {

      "endpoint": "/api/products/{id}",

      "method": "GET",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/products/{id}",

          "encoding": "json",

          "method": "GET",

          "host": ["http://product-service:8083"],

          "sd": "static"

        }

      ]

    },

    {

      "endpoint": "/api/user-profile/{id}",

      "method": "GET",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/users/{id}",

          "encoding": "json",

          "method": "GET",

          "host": ["http://user-service:8081"],

          "group": "user",

          "sd": "static"

        },

        {

          "url_pattern": "/orders/user/{id}",

          "encoding": "json",

          "method": "GET",

          "host": ["http://order-service:8082"],

          "group": "orders",

          "sd": "static"

        }

      ],

      "extra_config": {

        "qos/ratelimit/router": {

          "max_rate": 50,

          "client_max_rate": 5

        }

      }

    },

    {

      "endpoint": "/health",

      "method": "GET",

      "output_encoding": "json",

      "backend": [

        {

          "url_pattern": "/actuator/health",

          "encoding": "json",

          "method": "GET",

          "host": ["http://user-service:8081"],

          "group": "user-service",

          "sd": "static"

        },

        {

          "url_pattern": "/actuator/health",

          "encoding": "json",

          "method": "GET",

          "host": ["http://order-service:8082"],

          "group": "order-service",

          "sd": "static"

        },

        {

          "url_pattern": "/actuator/health",

          "encoding": "json",

          "method": "GET",

          "host": ["http://product-service:8083"],

          "group": "product-service",

          "sd": "static"

        }

      ]

    }

  ]

}
```