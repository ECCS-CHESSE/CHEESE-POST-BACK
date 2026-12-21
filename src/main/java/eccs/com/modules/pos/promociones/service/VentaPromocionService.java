package eccs.com.modules.pos.promociones.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.dtos.SucursalDto;
import eccs.com.modules.pos.promociones.dto.InsertarPromocionVentaRequestDto;
import eccs.com.modules.pos.promociones.dto.UpdatePromocionImagenRequestDto;

public interface VentaPromocionService {
    ResponseDto<Object> getPromocionesDisponibles(SucursalDto request);
    ResponseDto<Object> updatePromocionImagen(UpdatePromocionImagenRequestDto request);
    ResponseDto<Object> insertarPromocionVentaInfo(InsertarPromocionVentaRequestDto request);
}
