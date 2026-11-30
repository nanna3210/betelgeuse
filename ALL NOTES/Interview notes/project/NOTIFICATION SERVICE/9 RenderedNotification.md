---
notion_page_id: 3f5db6aa-17a8-815d-892e-c64d3c3179c5
---
```java 
import com.enterprise.notification.common.enums.Channel;  
  
import java.io.Serializable;  
import java.util.List;  
import java.util.Map;  
import java.util.UUID;  
  
/**  
 * Fully rendered, channel-specific content ready to hand to a provider adapter. * Produced by notification-template, consumed by notification-dispatcher. */public record RenderedNotification(  
  
        UUID dispatchId,  
        Channel channel,  
        String subject,          // email only; null otherwise  
        String body,              // HTML for email, plain text for SMS, JSON payload hint for push  
        String shortBody,         // SMS/push fallback truncated body  
        List<RenderedAction> actions,   // buttons/deep-links for push/in-app  
        Map<String, String> metadata,    // provider-specific hints (e.g. push collapse key)  
        String renderedFromTemplateVersionId  
) implements Serializable {  
  
    public record RenderedAction(String label, String deepLinkUrl, String style) implements Serializable {}  
}
```