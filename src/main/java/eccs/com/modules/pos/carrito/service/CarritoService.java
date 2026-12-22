package eccs.com.modules.pos.carrito.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.carrito.dto.CarritoCantidadRequestDto;

public interface CarritoService {
    ResponseDto<Object> cambiarCantidad(CarritoCantidadRequestDto request);
}
