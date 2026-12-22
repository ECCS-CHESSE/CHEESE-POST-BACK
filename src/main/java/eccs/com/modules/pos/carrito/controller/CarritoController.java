package eccs.com.modules.pos.carrito.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.carrito.dto.CarritoCantidadRequestDto;
import eccs.com.modules.pos.carrito.service.CarritoService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/pos")
@RequiredArgsConstructor
public class CarritoController {

    private final CarritoService carritoService;

    @PostMapping("/carrito/cantidad")
    public ResponseEntity<ResponseDto<Object>> cambiarCantidad(@Valid @RequestBody CarritoCantidadRequestDto request) {
        return ResponseEntity.ok(carritoService.cambiarCantidad(request));
    }
}
