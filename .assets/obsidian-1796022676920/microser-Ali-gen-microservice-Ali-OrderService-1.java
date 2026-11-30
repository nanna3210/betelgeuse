package com.example.nanna.service;

import com.example.nanna.entity.Order;
import com.example.nanna.entity.OrderStatus;
import com.example.nanna.events.OrderCreatedEvent;
import com.example.nanna.kf.OrderEventProducer;
import com.example.nanna.repos.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class OrderService {
	private final OrderRepository    orderRepository;
	private final OrderEventProducer orderEventProducer;
	
	
	
	@Transactional
	public UUID createOrder( UUID customerId,
			BigDecimal amount) {
		Order order = new Order();
		
		order.setCustomerId(customerId);
		order.setAmount(amount);
		order.setStatus( OrderStatus.CREATED);
		Order savedOrder = orderRepository.save(order);
		OrderCreatedEvent event =
				new OrderCreatedEvent(
						savedOrder.getId(),
						savedOrder.getCustomerId(),
						savedOrder.getAmount()
				);
		
		orderEventProducer.publish(event);
		return savedOrder.getId();
	}
}