package eccs.com.modules.pos.orden.service;

import eccs.com.core.dtos.ResponseDto;

public interface OrdenService {
    ResponseDto<Object> getValidarNumeroOrdenCorte(int idSucursal);
}
