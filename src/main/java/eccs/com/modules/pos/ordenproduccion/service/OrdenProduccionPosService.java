package eccs.com.modules.pos.ordenproduccion.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.ordenproduccion.dto.OrdenPrecioTamanoRequestDto;

public interface OrdenProduccionPosService {
    ResponseDto<Object> getOrdenPrecioTamano(OrdenPrecioTamanoRequestDto request);
}
