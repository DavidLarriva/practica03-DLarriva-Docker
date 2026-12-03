package com.distribuidos.inventario.controller;

import com.distribuidos.inventario.repository.ProductoRepository;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
public class HealthController {

    private final ProductoRepository repo;

    public HealthController(ProductoRepository repo) {
        this.repo = repo;
    }

    @GetMapping("/health")
    public Map<String, Object> health() {
        // Si la base de datos no responde, esta consulta lanza excepcion (HTTP 500)
        return Map.of("status", "UP", "productos", repo.count());
    }
}
